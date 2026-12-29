import 'package:flutter/material.dart';
import 'package:tasky/core/constants/app_sizes.dart';
import 'package:tasky/presentation/widgets/form_heading.dart';

/// Icon tile with a title and message used by every step of the guest flow.
class GuestTasksHeading extends StatelessWidget {
  const GuestTasksHeading({
    super.key,
    required this.title,
    required this.message,
  });

  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: EdgeInsets.all(AppSizes.s12),
          decoration: BoxDecoration(
            color: colorScheme.primaryContainer,
            borderRadius: BorderRadius.circular(AppSizes.r16),
          ),
          child: Icon(Icons.checklist_rounded, color: colorScheme.primary),
        ),
        SizedBox(height: AppSizes.s16),
        FormHeading(title: title, subtitle: message),
      ],
    );
  }
}
