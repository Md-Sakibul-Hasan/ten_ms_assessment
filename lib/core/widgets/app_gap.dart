import 'package:flutter/widgets.dart';

/// A small reusable spacer that works inside both [Row] and [Column].
class AppGap extends StatelessWidget {
  const AppGap(this.size, {super.key});

  final double size;

  @override
  Widget build(BuildContext context) => SizedBox.square(dimension: size);
}
