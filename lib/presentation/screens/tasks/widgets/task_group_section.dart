import 'package:flutter/material.dart';
import 'package:tasky/core/constants/app_sizes.dart';
import 'package:tasky/domain/entities/task_instance.dart';
import 'package:tasky/presentation/widgets/section_header.dart';
import 'package:tasky/presentation/widgets/task_card.dart';

/// A heading and the task cards that belong under it.
class TaskGroupSection extends StatelessWidget {
  const TaskGroupSection({
    super.key,
    required this.title,
    required this.instances,
    required this.now,
    required this.isBusy,
    required this.onTap,
    required this.onToggle,
  });

  final String title;
  final List<TaskInstance> instances;
  final DateTime now;
  final bool Function(TaskInstance instance) isBusy;
  final ValueChanged<TaskInstance> onTap;
  final ValueChanged<TaskInstance> onToggle;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(title: title),
        SizedBox(height: AppSizes.s8),
        for (final instance in instances)
          TaskCard(
            key: ValueKey(instance.key),
            instance: instance,
            now: now,
            isBusy: isBusy(instance),
            onTap: () => onTap(instance),
            onToggle: () => onToggle(instance),
          ),
        SizedBox(height: AppSizes.s12),
      ],
    );
  }
}
