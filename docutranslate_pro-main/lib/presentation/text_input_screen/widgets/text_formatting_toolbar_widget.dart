import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class TextFormattingToolbarWidget extends StatelessWidget {
  final bool isBoldEnabled;
  final bool isItalicEnabled;
  final bool isBulletEnabled;
  final VoidCallback onBoldToggle;
  final VoidCallback onItalicToggle;
  final VoidCallback onBulletToggle;

  const TextFormattingToolbarWidget({
    Key? key,
    required this.isBoldEnabled,
    required this.isItalicEnabled,
    required this.isBulletEnabled,
    required this.onBoldToggle,
    required this.onItalicToggle,
    required this.onBulletToggle,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
      decoration: BoxDecoration(
        color: AppTheme.lightTheme.colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppTheme.lightTheme.colorScheme.outline.withValues(alpha: 0.5),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Text(
            'Format:',
            style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w500,
              color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
            ),
          ),
          SizedBox(width: 4.w),

          // Bold button
          _buildFormatButton(
            icon: 'format_bold',
            isActive: isBoldEnabled,
            onTap: onBoldToggle,
            tooltip: 'Bold',
          ),

          SizedBox(width: 2.w),

          // Italic button
          _buildFormatButton(
            icon: 'format_italic',
            isActive: isItalicEnabled,
            onTap: onItalicToggle,
            tooltip: 'Italic',
          ),

          SizedBox(width: 2.w),

          // Bullet points button
          _buildFormatButton(
            icon: 'format_list_bulleted',
            isActive: isBulletEnabled,
            onTap: onBulletToggle,
            tooltip: 'Bullet Points',
          ),
        ],
      ),
    );
  }

  Widget _buildFormatButton({
    required String icon,
    required bool isActive,
    required VoidCallback onTap,
    required String tooltip,
  }) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          padding: EdgeInsets.all(2.w),
          decoration: BoxDecoration(
            color: isActive
                ? AppTheme.lightTheme.colorScheme.primary.withValues(alpha: 0.1)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
            border: isActive
                ? Border.all(
                    color: AppTheme.lightTheme.colorScheme.primary
                        .withValues(alpha: 0.3),
                    width: 1,
                  )
                : null,
          ),
          child: CustomIconWidget(
            iconName: icon,
            color: isActive
                ? AppTheme.lightTheme.colorScheme.primary
                : AppTheme.lightTheme.colorScheme.onSurfaceVariant,
            size: 20,
          ),
        ),
      ),
    );
  }
}
