import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class OfflineStatusWidget extends StatelessWidget {
  final bool isOfflineReady;
  final bool hasNetworkConnection;

  const OfflineStatusWidget({
    Key? key,
    required this.isOfflineReady,
    required this.hasNetworkConnection,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      width: double.infinity,
      margin: EdgeInsets.symmetric(vertical: 1.h),
      child: Material(
        elevation: 1,
        borderRadius: BorderRadius.circular(8),
        color: _getStatusColor(theme).withValues(alpha: 0.1),
        child: Container(
          padding: EdgeInsets.symmetric(
            horizontal: 4.w,
            vertical: 1.5.h,
          ),
          child: Row(
            children: [
              CustomIconWidget(
                iconName: _getStatusIcon(),
                color: _getStatusColor(theme),
                size: 5.w,
              ),
              SizedBox(width: 3.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _getStatusTitle(),
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                        fontSize: 13.sp,
                        color: _getStatusColor(theme),
                      ),
                    ),
                    Text(
                      _getStatusSubtitle(),
                      style: theme.textTheme.bodySmall?.copyWith(
                        fontSize: 11.sp,
                        color:
                            theme.colorScheme.onSurface.withValues(alpha: 0.7),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _getStatusIcon() {
    if (!hasNetworkConnection && isOfflineReady) {
      return 'offline_bolt';
    } else if (!hasNetworkConnection && !isOfflineReady) {
      return 'cloud_off';
    } else if (hasNetworkConnection && isOfflineReady) {
      return 'cloud_done';
    } else {
      return 'cloud_download';
    }
  }

  String _getStatusTitle() {
    if (!hasNetworkConnection && isOfflineReady) {
      return 'Offline Mode Active';
    } else if (!hasNetworkConnection && !isOfflineReady) {
      return 'No Connection';
    } else if (hasNetworkConnection && isOfflineReady) {
      return 'Ready for Offline Use';
    } else {
      return 'Downloading Models';
    }
  }

  String _getStatusSubtitle() {
    if (!hasNetworkConnection && isOfflineReady) {
      return 'Translation models available offline';
    } else if (!hasNetworkConnection && !isOfflineReady) {
      return 'Connect to download translation models';
    } else if (hasNetworkConnection && isOfflineReady) {
      return 'All features available';
    } else {
      return 'Preparing offline translation capability';
    }
  }

  Color _getStatusColor(ThemeData theme) {
    if (!hasNetworkConnection && isOfflineReady) {
      return AppTheme.getSuccessColor(theme.brightness == Brightness.light);
    } else if (!hasNetworkConnection && !isOfflineReady) {
      return theme.colorScheme.error;
    } else if (hasNetworkConnection && isOfflineReady) {
      return AppTheme.getSuccessColor(theme.brightness == Brightness.light);
    } else {
      return AppTheme.getWarningColor(theme.brightness == Brightness.light);
    }
  }
}
