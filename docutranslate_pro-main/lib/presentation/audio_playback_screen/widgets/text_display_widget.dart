import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class TextDisplayWidget extends StatelessWidget {
  final String text;
  final int currentSentenceIndex;
  final List<String> sentences;

  const TextDisplayWidget({
    Key? key,
    required this.text,
    required this.currentSentenceIndex,
    required this.sentences,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      constraints: BoxConstraints(
        minHeight: 25.h,
        maxHeight: 40.h,
      ),
      padding: EdgeInsets.all(4.w),
      decoration: BoxDecoration(
        color: AppTheme.lightTheme.colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppTheme.lightTheme.colorScheme.outline.withValues(alpha: 0.3),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: AppTheme.lightTheme.colorScheme.shadow,
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            children: [
              CustomIconWidget(
                iconName: 'text_fields',
                color: AppTheme.lightTheme.colorScheme.primary,
                size: 20,
              ),
              SizedBox(width: 2.w),
              Text(
                'Translated Text',
                style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.lightTheme.colorScheme.primary,
                ),
              ),
              const Spacer(),
              if (sentences.isNotEmpty)
                Container(
                  padding:
                      EdgeInsets.symmetric(horizontal: 3.w, vertical: 0.5.h),
                  decoration: BoxDecoration(
                    color: AppTheme.lightTheme.colorScheme.primaryContainer,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '${currentSentenceIndex + 1}/${sentences.length}',
                    style: AppTheme.lightTheme.textTheme.labelMedium?.copyWith(
                      fontSize: 12.sp,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.lightTheme.colorScheme.onPrimaryContainer,
                    ),
                  ),
                ),
            ],
          ),

          SizedBox(height: 2.h),

          // Text content
          Expanded(
            child: SingleChildScrollView(
              child: text.isEmpty ? _buildEmptyState() : _buildTextContent(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CustomIconWidget(
            iconName: 'text_snippet',
            color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
            size: 48,
          ),
          SizedBox(height: 2.h),
          Text(
            'No text available for playback',
            style: AppTheme.lightTheme.textTheme.bodyLarge?.copyWith(
              fontSize: 16.sp,
              color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildTextContent() {
    if (sentences.isEmpty) {
      return Text(
        text,
        style: AppTheme.lightTheme.textTheme.bodyLarge?.copyWith(
          fontSize: 16.sp,
          height: 1.6,
          color: AppTheme.lightTheme.colorScheme.onSurface,
        ),
      );
    }

    return RichText(
      text: TextSpan(
        children: sentences.asMap().entries.map((entry) {
          final index = entry.key;
          final sentence = entry.value;
          final isCurrentSentence = index == currentSentenceIndex;

          return TextSpan(
            text: sentence + (index < sentences.length - 1 ? ' ' : ''),
            style: AppTheme.lightTheme.textTheme.bodyLarge?.copyWith(
              fontSize: 16.sp,
              height: 1.6,
              color: isCurrentSentence
                  ? AppTheme.lightTheme.colorScheme.primary
                  : AppTheme.lightTheme.colorScheme.onSurface,
              backgroundColor: isCurrentSentence
                  ? AppTheme.lightTheme.colorScheme.primaryContainer
                      .withValues(alpha: 0.3)
                  : null,
              fontWeight: isCurrentSentence ? FontWeight.w600 : FontWeight.w400,
            ),
          );
        }).toList(),
      ),
    );
  }
}
