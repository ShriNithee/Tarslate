import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';
import '../../../widgets/custom_icon_widget.dart';

class RecentFilesWidget extends StatelessWidget {
  final List<Map<String, dynamic>> recentFiles;
  final Function(Map<String, dynamic>) onFileTap;

  const RecentFilesWidget({
    Key? key,
    required this.recentFiles,
    required this.onFileTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    if (recentFiles.isEmpty) {
      return SizedBox.shrink();
    }

    return Container(
      width: double.infinity,
      margin: EdgeInsets.symmetric(vertical: 2.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Recent Files',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
              fontSize: 16.sp,
              color: theme.colorScheme.onSurface,
            ),
          ),
          SizedBox(height: 1.5.h),
          SizedBox(
            height: 12.h,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: recentFiles.length > 3 ? 3 : recentFiles.length,
              itemBuilder: (context, index) {
                final file = recentFiles[index];
                return _buildRecentFileCard(context, file, theme);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecentFileCard(
      BuildContext context, Map<String, dynamic> file, ThemeData theme) {
    final String fileName = file['name'] as String? ?? 'Unknown File';
    final String fileType = file['type'] as String? ?? 'document';
    final DateTime lastModified =
        file['lastModified'] as DateTime? ?? DateTime.now();

    String getFileIcon(String type) {
      switch (type.toLowerCase()) {
        case 'pdf':
          return 'picture_as_pdf';
        case 'doc':
        case 'docx':
          return 'description';
        case 'image':
          return 'image';
        case 'text':
          return 'text_snippet';
        default:
          return 'insert_drive_file';
      }
    }

    String formatDate(DateTime date) {
      final now = DateTime.now();
      final difference = now.difference(date);

      if (difference.inDays == 0) {
        return 'Today';
      } else if (difference.inDays == 1) {
        return 'Yesterday';
      } else if (difference.inDays < 7) {
        return '${difference.inDays} days ago';
      } else {
        return '${date.day}/${date.month}/${date.year}';
      }
    }

    return Container(
      width: 35.w,
      margin: EdgeInsets.only(right: 3.w),
      child: Material(
        elevation: 2,
        borderRadius: BorderRadius.circular(12),
        color: theme.cardColor,
        child: InkWell(
          onTap: () {
            HapticFeedback.lightImpact();
            onFileTap(file);
          },
          borderRadius: BorderRadius.circular(12),
          child: Container(
            padding: EdgeInsets.all(3.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 8.w,
                      height: 8.w,
                      decoration: BoxDecoration(
                        color: theme.primaryColor.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Center(
                        child: CustomIconWidget(
                          iconName: getFileIcon(fileType),
                          color: theme.primaryColor,
                          size: 4.w,
                        ),
                      ),
                    ),
                    Spacer(),
                    CustomIconWidget(
                      iconName: 'more_vert',
                      color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                      size: 4.w,
                    ),
                  ],
                ),
                SizedBox(height: 1.h),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        fileName,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                          fontSize: 13.sp,
                          color: theme.colorScheme.onSurface,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Spacer(),
                      Text(
                        formatDate(lastModified),
                        style: theme.textTheme.bodySmall?.copyWith(
                          fontSize: 11.sp,
                          color: theme.colorScheme.onSurface
                              .withValues(alpha: 0.6),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
