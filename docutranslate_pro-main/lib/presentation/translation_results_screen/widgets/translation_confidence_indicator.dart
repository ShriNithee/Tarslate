import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class TranslationConfidenceIndicator extends StatelessWidget {
  final double confidence;

  const TranslationConfidenceIndicator({
    Key? key,
    required this.confidence,
  }) : super(key: key);

  Color _getConfidenceColor() {
    if (confidence >= 0.8) {
      return AppTheme
          .lightTheme.colorScheme.tertiary; // Green for high confidence
    } else if (confidence >= 0.6) {
      return Colors.orange; // Orange for medium confidence
    } else {
      return AppTheme.lightTheme.colorScheme.error; // Red for low confidence
    }
  }

  String _getConfidenceText() {
    if (confidence >= 0.8) {
      return 'High Quality';
    } else if (confidence >= 0.6) {
      return 'Good Quality';
    } else {
      return 'Basic Quality';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
      padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.5.h),
      decoration: BoxDecoration(
        color: _getConfidenceColor().withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: _getConfidenceColor().withValues(alpha: 0.3),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          CustomIconWidget(
            iconName: confidence >= 0.8
                ? 'check_circle'
                : confidence >= 0.6
                    ? 'info'
                    : 'warning',
            color: _getConfidenceColor(),
            size: 5.w,
          ),
          SizedBox(width: 3.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Translation Quality',
                  style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                    color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                  ),
                ),
                SizedBox(height: 0.5.h),
                Row(
                  children: [
                    Text(
                      _getConfidenceText(),
                      style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: _getConfidenceColor(),
                      ),
                    ),
                    SizedBox(width: 2.w),
                    Text(
                      '(${(confidence * 100).toInt()}%)',
                      style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                        color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Container(
            width: 20.w,
            height: 1.h,
            decoration: BoxDecoration(
              color: AppTheme.lightTheme.colorScheme.outline
                  .withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(4),
            ),
            child: FractionallySizedBox(
              alignment: Alignment.centerLeft,
              widthFactor: confidence,
              child: Container(
                decoration: BoxDecoration(
                  color: _getConfidenceColor(),
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
