import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';
import './language_card_widget.dart';

class LanguageSectionWidget extends StatelessWidget {
  final String title;
  final String selectedLanguageCode;
  final List<Map<String, dynamic>> languages;
  final Function(String) onLanguageSelected;
  final Function(String)? onAudioPreview;
  final bool showAutoDetect;
  final double? confidenceLevel;

  const LanguageSectionWidget({
    Key? key,
    required this.title,
    required this.selectedLanguageCode,
    required this.languages,
    required this.onLanguageSelected,
    this.onAudioPreview,
    this.showAutoDetect = false,
    this.confidenceLevel,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Section Title
          Container(
            padding: EdgeInsets.symmetric(horizontal: 2.w, vertical: 1.h),
            child: Text(
              title,
              style: AppTheme.lightTheme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w700,
                color: AppTheme.lightTheme.colorScheme.onSurface,
              ),
            ),
          ),

          SizedBox(height: 1.h),

          // Auto-detect option (for input language)
          if (showAutoDetect) ...[
            Container(
              margin: EdgeInsets.symmetric(horizontal: 2.w),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: () => onLanguageSelected('auto'),
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    constraints: BoxConstraints(
                      minHeight: 8.h,
                      maxHeight: 12.h,
                    ),
                    padding:
                        EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
                    decoration: BoxDecoration(
                      color: selectedLanguageCode == 'auto'
                          ? AppTheme.lightTheme.primaryColor
                              .withValues(alpha: 0.1)
                          : AppTheme.lightTheme.colorScheme.surface,
                      border: Border.all(
                        color: selectedLanguageCode == 'auto'
                            ? AppTheme.lightTheme.primaryColor
                            : AppTheme.lightTheme.colorScheme.outline
                                .withValues(alpha: 0.3),
                        width: selectedLanguageCode == 'auto' ? 2.0 : 1.0,
                      ),
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: selectedLanguageCode == 'auto'
                          ? [
                              BoxShadow(
                                color: AppTheme.lightTheme.primaryColor
                                    .withValues(alpha: 0.2),
                                blurRadius: 8,
                                offset: const Offset(0, 2),
                              ),
                            ]
                          : [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.05),
                                blurRadius: 4,
                                offset: const Offset(0, 1),
                              ),
                            ],
                    ),
                    child: Row(
                      children: [
                        // Auto-detect Icon
                        Container(
                          width: 12.w,
                          height: 12.w,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(8),
                            color: AppTheme.lightTheme.primaryColor
                                .withValues(alpha: 0.1),
                            border: Border.all(
                              color: AppTheme.lightTheme.primaryColor
                                  .withValues(alpha: 0.3),
                            ),
                          ),
                          child: CustomIconWidget(
                            iconName: 'auto_awesome',
                            size: 20,
                            color: AppTheme.lightTheme.primaryColor,
                          ),
                        ),

                        SizedBox(width: 4.w),

                        // Auto-detect Text and Confidence
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                'Auto-detect Language',
                                style: AppTheme.lightTheme.textTheme.titleMedium
                                    ?.copyWith(
                                  fontWeight: FontWeight.w600,
                                  color: selectedLanguageCode == 'auto'
                                      ? AppTheme.lightTheme.primaryColor
                                      : AppTheme
                                          .lightTheme.colorScheme.onSurface,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              if (confidenceLevel != null &&
                                  selectedLanguageCode == 'auto') ...[
                                SizedBox(height: 0.5.h),
                                Row(
                                  children: [
                                    Text(
                                      'Confidence: ${(confidenceLevel! * 100).toInt()}%',
                                      style: AppTheme
                                          .lightTheme.textTheme.bodySmall
                                          ?.copyWith(
                                        color: AppTheme.lightTheme.colorScheme
                                            .onSurfaceVariant,
                                      ),
                                    ),
                                    SizedBox(width: 2.w),
                                    Expanded(
                                      child: LinearProgressIndicator(
                                        value: confidenceLevel,
                                        backgroundColor: AppTheme
                                            .lightTheme.colorScheme.outline
                                            .withValues(alpha: 0.2),
                                        valueColor:
                                            AlwaysStoppedAnimation<Color>(
                                          confidenceLevel! > 0.7
                                              ? AppTheme.getSuccessColor(true)
                                              : confidenceLevel! > 0.4
                                                  ? AppTheme.getWarningColor(
                                                      true)
                                                  : AppTheme.lightTheme
                                                      .colorScheme.error,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ],
                          ),
                        ),

                        // Selection Indicator
                        Container(
                          width: 6.w,
                          height: 6.w,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: selectedLanguageCode == 'auto'
                                ? AppTheme.lightTheme.primaryColor
                                : Colors.transparent,
                            border: Border.all(
                              color: selectedLanguageCode == 'auto'
                                  ? AppTheme.lightTheme.primaryColor
                                  : AppTheme.lightTheme.colorScheme.outline,
                              width: 2,
                            ),
                          ),
                          child: selectedLanguageCode == 'auto'
                              ? CustomIconWidget(
                                  iconName: 'check',
                                  size: 12,
                                  color: Colors.white,
                                )
                              : null,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),

            SizedBox(height: 2.h),

            // Divider
            Container(
              margin: EdgeInsets.symmetric(horizontal: 2.w),
              child: Row(
                children: [
                  Expanded(
                    child: Divider(
                      color: AppTheme.lightTheme.colorScheme.outline
                          .withValues(alpha: 0.3),
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 4.w),
                    child: Text(
                      'OR',
                      style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                        color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Divider(
                      color: AppTheme.lightTheme.colorScheme.outline
                          .withValues(alpha: 0.3),
                    ),
                  ),
                ],
              ),
            ),

            SizedBox(height: 2.h),
          ],

          // Language Cards
          Column(
            children: languages.map((language) {
              return LanguageCardWidget(
                languageCode: language['code'] as String,
                languageName: language['name'] as String,
                nativeLanguageName: language['nativeName'] as String,
                flagIcon: language['flag'] as String,
                isSelected: selectedLanguageCode == language['code'],
                onTap: () => onLanguageSelected(language['code'] as String),
                onAudioPreview: onAudioPreview != null
                    ? () => onAudioPreview!(language['code'] as String)
                    : null,
                isOfflineAvailable:
                    language['isOfflineAvailable'] as bool? ?? true,
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}
