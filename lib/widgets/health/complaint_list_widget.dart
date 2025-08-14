import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import '../../models/health/complaint_model.dart';

class ComplaintListWidget extends StatelessWidget {
  final List<ComplaintModel> complaints;
  final void Function(ComplaintModel)? onResolveComplaint;
  const ComplaintListWidget(
      {super.key, required this.complaints, this.onResolveComplaint});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 16.0, horizontal: 8.0),
          child: Text(tr('complaints'),
              style: TextStyle(
                color: Theme.of(context).colorScheme.error,
                fontSize: 20,
                fontWeight: FontWeight.bold,
                shadows: <Shadow>[
                  Shadow(
                      blurRadius: 8,
                      color:
                          Theme.of(context).colorScheme.error.withOpacity(0.5)),
                ],
              )),
        ),
        ...complaints.map((ComplaintModel complaint) => Container(
              margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(18),
                gradient: LinearGradient(
                  colors: <Color>[
                    Theme.of(context)
                        .colorScheme
                        .errorContainer
                        .withOpacity(0.25),
                    Theme.of(context)
                        .colorScheme
                        .secondaryContainer
                        .withOpacity(0.25),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                boxShadow: <BoxShadow>[
                  BoxShadow(
                    color:
                        Theme.of(context).colorScheme.error.withOpacity(0.25),
                    blurRadius: 12,
                    spreadRadius: 2,
                    offset: const Offset(0, 4),
                  ),
                ],
                border: Border.all(
                    color:
                        Theme.of(context).colorScheme.error.withOpacity(0.35),
                    width: 1.5),
              ),
              child: ListTile(
                leading: Icon(Icons.report,
                    color: Theme.of(context).colorScheme.error,
                    size: 28,
                    shadows: <Shadow>[
                      Shadow(
                          blurRadius: 8,
                          color: Theme.of(context)
                              .colorScheme
                              .error
                              .withOpacity(0.4)),
                    ]),
                title: Text(complaint.message,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onSurface,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    )),
                subtitle: Text(complaint.status ?? '',
                    style: TextStyle(
                      color: Theme.of(context)
                          .colorScheme
                          .onSurface
                          .withOpacity(0.7),
                      fontSize: 14,
                    )),
                trailing: (complaint.status != null &&
                        complaint.status!.toLowerCase() == 'resolved')
                    ? Icon(Icons.check_circle,
                        color: Theme.of(context).colorScheme.tertiary)
                    : IconButton(
                        icon: Icon(Icons.done,
                            color: Theme.of(context).colorScheme.secondary),
                        onPressed: onResolveComplaint != null
                            ? () => onResolveComplaint!(complaint)
                            : null,
                      ),
              ),
            ))
      ],
    );
  }
}
