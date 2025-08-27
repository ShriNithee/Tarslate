import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';
import '../../../widgets/custom_icon_widget.dart';

class ToggleOptionWidget extends StatelessWidget {
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;
  final String iconName;

  const ToggleOptionWidget({
    Key? key,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
    required this.iconName,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      width: double.infinity,
      margin: EdgeInsets.symmetric(vertical: 1.h),
      child: Material(
        elevation: 1,
        borderRadius: BorderRadius.circular(12),
        color: theme.cardColor,
        child: Container(
          padding: EdgeInsets.all(4.w),
          child: Row(
            children: [
              Container(
                width: 10.w,
                height: 10.w,
                decoration: BoxDecoration(
                  color: value
                      ? theme.primaryColor.withValues(alpha: 0.1)
                      : theme.colorScheme.onSurface.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Center(
                  child: CustomIconWidget(
                    iconName: iconName,
                    color: value
                        ? theme.primaryColor
                        : theme.colorScheme.onSurface.withValues(alpha: 0.6),
                    size: 5.w,
                  ),
                ),
              ),
              SizedBox(width: 4.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                        fontSize: 15.sp,
                        color: theme.colorScheme.onSurface,
                      ),
                    ),
                    SizedBox(height: 0.5.h),
                    Text(
                      subtitle,
                      style: theme.textTheme.bodySmall?.copyWith(
                        fontSize: 12.sp,
                        color:
                            theme.colorScheme.onSurface.withValues(alpha: 0.7),
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              SizedBox(width: 2.w),
              Transform.scale(
                scale: 1.2,
                child: Switch(
                  value: value,
                  onChanged: (newValue) {
                    HapticFeedback.lightImpact();
                    onChanged(newValue);
                  },
                  activeColor: theme.primaryColor,
                  activeTrackColor: theme.primaryColor.withValues(alpha: 0.3),
                  inactiveThumbColor:
                      theme.colorScheme.onSurface.withValues(alpha: 0.6),
                  inactiveTrackColor:
                      theme.colorScheme.onSurface.withValues(alpha: 0.2),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
