import 'package:freezed_annotation/freezed_annotation.dart';

import 'notice_model.dart';

part 'notices_response_model.freezed.dart';
part 'notices_response_model.g.dart';

/// Envelope returned by `GET /notices`: `{ server_time, notices: [...] }`.
@freezed
abstract class NoticesResponseModel with _$NoticesResponseModel {
  const factory NoticesResponseModel({
    @JsonKey(name: 'server_time') required String serverTime,
    required List<NoticeModel> notices,
  }) = _NoticesResponseModel;

  factory NoticesResponseModel.fromJson(Map<String, dynamic> json) =>
      _$NoticesResponseModelFromJson(json);
}
