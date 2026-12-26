import 'package:flutter/material.dart';

import 'package:grab_driver/shared/ui/app_colors.dart';

enum ApplicationStepStatus { done, inProgress, notStarted }

/// One step of an application: an icon with a title and a detail below it.
class ApplicationStepRow extends StatelessWidget {
  const ApplicationStepRow({
    super.key,
    required this.status,
    required this.title,
    this.detail,
  });

  final ApplicationStepStatus status;
  final String title;
  final String? detail;

  @override
  Widget build(BuildContext context) {
    final detail = this.detail;

    return Row(
      children: [
        _StepIcon(status: status),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: status == ApplicationStepStatus.notStarted
                      ? AppColors.inactiveText
                      : AppColors.text,
                ),
              ),
              if (detail != null)
                Text(
                  detail,
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppColors.mutedText,
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _StepIcon extends StatelessWidget {
  const _StepIcon({required this.status});

  final ApplicationStepStatus status;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 24,
      height: 24,
      decoration: switch (status) {
        ApplicationStepStatus.done => const BoxDecoration(
          color: AppColors.green,
          shape: BoxShape.circle,
        ),
        ApplicationStepStatus.inProgress => BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.orange, width: 6),
        ),
        ApplicationStepStatus.notStarted => BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.inactiveBorder, width: 2),
        ),
      },
      child: status == ApplicationStepStatus.done
          ? const Icon(Icons.check_rounded, size: 18, color: Colors.white)
          : null,
    );
  }
}
