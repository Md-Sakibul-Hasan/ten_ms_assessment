import 'package:dio/dio.dart';

import '../../../../core/errors/app_exception.dart';
import '../models/notices_response_model.dart';
import 'notice_remote_data_source.dart';

/// Dio-backed implementation of [NoticeRemoteDataSource].
///
/// It only knows about the HTTP contract; the actual server is supplied via
/// Dio's adapter (the mock adapter in this project). Transport failures are
/// translated into the app's shared exceptions so callers never see Dio types.
class NoticeRemoteDataSourceImpl implements NoticeRemoteDataSource {
  NoticeRemoteDataSourceImpl({required Dio dio}) : _dio = dio;

  final Dio _dio;

  @override
  Future<NoticesResponseModel> fetchNotices({bool unreadOnly = false}) async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        '/notices',
        queryParameters: unreadOnly
            ? <String, dynamic>{'filter': 'unread'}
            : null,
      );
      final data = response.data;
      if (data == null) {
        throw const ParsingException(message: 'Empty notices response.');
      }
      return NoticesResponseModel.fromJson(data);
    } on DioException catch (error) {
      throw _mapDioError(error);
    } on AppException {
      rethrow;
    } catch (error) {
      throw ParsingException(cause: error);
    }
  }

  @override
  Future<void> markAsRead(String id) async {
    try {
      await _dio.post<Map<String, dynamic>>('/notices/$id/read');
    } on DioException catch (error) {
      throw _mapDioError(error);
    }
  }

  @override
  Future<int> markAllAsRead() async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        '/notices/read-all',
      );
      final updated = response.data?['updated'];
      if (updated is! int) {
        throw const ParsingException(message: 'Missing updated count.');
      }
      return updated;
    } on DioException catch (error) {
      throw _mapDioError(error);
    } on AppException {
      rethrow;
    } catch (error) {
      throw ParsingException(cause: error);
    }
  }

  AppException _mapDioError(DioException error) {
    return switch (error.type) {
      DioExceptionType.connectionTimeout ||
      DioExceptionType.sendTimeout ||
      DioExceptionType.receiveTimeout ||
      DioExceptionType.transformTimeout => RequestTimeoutException(
        cause: error,
      ),
      DioExceptionType.connectionError => NetworkException(cause: error),
      DioExceptionType.badResponse => ServerException(
        statusCode: error.response?.statusCode,
        cause: error,
      ),
      DioExceptionType.cancel => const UnknownException(
        message: 'The request was cancelled.',
      ),
      DioExceptionType.badCertificate ||
      DioExceptionType.unknown => UnknownException(cause: error),
    };
  }
}
