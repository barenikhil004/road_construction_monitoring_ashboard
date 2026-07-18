import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';

enum ProjectStatus {
  planning,
  foundation,
  laying,
  finishing,
  completed,
  delayed;

  String get displayName {
    switch (this) {
      case ProjectStatus.planning:
        return 'Planning';
      case ProjectStatus.foundation:
        return 'Foundation';
      case ProjectStatus.laying:
        return 'Road Laying';
      case ProjectStatus.finishing:
        return 'Finishing';
      case ProjectStatus.completed:
        return 'Completed';
      case ProjectStatus.delayed:
        return 'Delayed';
    }
  }

  Color get color {
    switch (this) {
      case ProjectStatus.planning:
        return AppColors.statusPlanning;
      case ProjectStatus.foundation:
        return AppColors.statusFoundation;
      case ProjectStatus.laying:
        return AppColors.statusLaying;
      case ProjectStatus.finishing:
        return AppColors.statusFinishing;
      case ProjectStatus.completed:
        return AppColors.statusCompleted;
      case ProjectStatus.delayed:
        return AppColors.statusDelayed;
    }
  }
}
