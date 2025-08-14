import 'package:flutter/material.dart';

class CustomDivider extends StatelessWidget {
  const CustomDivider({
    super.key,
    required this.title,
  });
  final String title;
  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Expanded(
            child: Divider(
          color: Theme.of(context).colorScheme.onSurface.withOpacity(0.2),
          thickness: 1,
          endIndent: 10,
        )),
        Text(
          title,
          style: Theme.of(context).textTheme.bodySmall,
        ),
        Expanded(
            child: Divider(
          color: Theme.of(context).colorScheme.onSurface.withOpacity(0.2),
          thickness: 1,
          indent: 10,
        )),
      ],
    );
  }
}
