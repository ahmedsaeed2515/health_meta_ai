import 'package:flutter/material.dart';

class HealthTipsWidget extends StatelessWidget {
  final List<String> tips;
  const HealthTipsWidget({super.key, required this.tips});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 16.0, horizontal: 8.0),
          child: Text(
            'Health Tips',
            style: TextStyle(
              color: Theme.of(context).colorScheme.primary,
              fontSize: 20,
              fontWeight: FontWeight.bold,
              shadows: <Shadow>[
                Shadow(
                  blurRadius: 8,
                  color: Theme.of(context).colorScheme.primary.withOpacity(0.4),
                ),
              ],
            ),
          ),
        ),
        ...tips.map(
          (String tip) => Container(
            margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              gradient: LinearGradient(
                colors: <Color>[
                  Theme.of(context)
                      .colorScheme
                      .primaryContainer
                      .withOpacity(0.2),
                  Theme.of(context)
                      .colorScheme
                      .secondaryContainer
                      .withOpacity(0.2),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              boxShadow: <BoxShadow>[
                BoxShadow(
                  color:
                      Theme.of(context).colorScheme.primary.withOpacity(0.25),
                  blurRadius: 12,
                  spreadRadius: 2,
                  offset: const Offset(0, 4),
                ),
              ],
              border: Border.all(
                color: Theme.of(context).colorScheme.primary.withOpacity(0.3),
                width: 1.5,
              ),
            ),
            child: ListTile(
              leading: Icon(
                Icons.lightbulb,
                color: Theme.of(context).colorScheme.primary,
                size: 28,
                shadows: <Shadow>[
                  Shadow(
                    blurRadius: 8,
                    color:
                        Theme.of(context).colorScheme.primary.withOpacity(0.4),
                  ),
                ],
              ),
              title: Text(
                tip,
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onSurface,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
