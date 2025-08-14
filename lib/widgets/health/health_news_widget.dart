import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import '../../models/health/news_model.dart';

class HealthNewsWidget extends StatelessWidget {
  final List<NewsModel> newsList;
  const HealthNewsWidget({super.key, required this.newsList});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 16.0, horizontal: 8.0),
          child: Text(
            tr('health_news'),
            style: TextStyle(
              color: Theme.of(context).colorScheme.primary,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        ...newsList.map(
          (NewsModel news) => Container(
            margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              gradient: LinearGradient(
                colors: <Color>[
                  Theme.of(context).colorScheme.surface.withOpacity(0.08),
                  Theme.of(context).colorScheme.primary.withOpacity(0.08),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              boxShadow: <BoxShadow>[
                BoxShadow(
                  color: Theme.of(context).colorScheme.primary.withOpacity(0.2),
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
                Icons.article,
                color: Theme.of(context).colorScheme.primary,
                size: 28,
                shadows: <Shadow>[
                  Shadow(
                    blurRadius: 8,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ],
              ),
              title: Text(
                news.title,
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onSurface,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                  shadows: <Shadow>[
                    Shadow(
                      blurRadius: 6,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  ],
                ),
              ),
              subtitle: Text(
                news.summary,
                style: TextStyle(
                    color: Theme.of(context)
                        .colorScheme
                        .onSurface
                        .withOpacity(0.7),
                    fontSize: 14),
              ),
              trailing: Icon(Icons.chevron_right,
                  color: Theme.of(context).colorScheme.primary),
              onTap: () {
                // TODO: Open news details or link
              },
            ),
          ),
        ),
      ],
    );
  }
}
