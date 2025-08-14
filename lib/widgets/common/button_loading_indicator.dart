import 'package:flutter/material.dart';

class ButtonLoadingIndicator extends StatelessWidget {
  const ButtonLoadingIndicator({
    super.key,
    this.color,
    this.radius,
  });

  final Color? color;
  final double? radius;
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: radius ?? 20,
      width: radius ?? 20,
      child: CircularProgressIndicator(
        color: color ?? Theme.of(context).colorScheme.onPrimary,
        strokeCap: StrokeCap.round,
        strokeWidth: 2.5,
      ),
    );
  }
}
