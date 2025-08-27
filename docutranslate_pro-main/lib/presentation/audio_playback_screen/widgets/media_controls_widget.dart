import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class MediaControlsWidget extends StatelessWidget {
  final bool isPlaying;
  final VoidCallback onPlayPause;
  final VoidCallback onPrevious;
  final VoidCallback onNext;
  final VoidCallback onStop;
  final double playbackSpeed;
  final ValueChanged<double> onSpeedChanged;

  const MediaControlsWidget({
    Key? key,
    required this.isPlaying,
    required this.onPlayPause,
    required this.onPrevious,
    required this.onNext,
    required this.onStop,
    required this.playbackSpeed,
    required this.onSpeedChanged,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 3.h),
      decoration: BoxDecoration(
        color: AppTheme.lightTheme.colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppTheme.lightTheme.colorScheme.shadow,
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          // Main playback controls
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              // Previous button
              _buildControlButton(
                iconName: 'skip_previous',
                onPressed: onPrevious,
                size: 20.w,
                semanticLabel: 'Previous sentence',
              ),

              // Play/Pause button (larger)
              _buildControlButton(
                iconName: isPlaying ? 'pause' : 'play_arrow',
                onPressed: onPlayPause,
                size: 25.w,
                isPrimary: true,
                semanticLabel: isPlaying ? 'Pause' : 'Play',
              ),

              // Next button
              _buildControlButton(
                iconName: 'skip_next',
                onPressed: onNext,
                size: 20.w,
                semanticLabel: 'Next sentence',
              ),
            ],
          ),

          SizedBox(height: 2.h),

          // Stop and Speed controls
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              // Stop button
              _buildControlButton(
                iconName: 'stop',
                onPressed: onStop,
                size: 15.w,
                semanticLabel: 'Stop playback',
              ),

              // Speed control
              Expanded(
                child: Container(
                  margin: EdgeInsets.symmetric(horizontal: 4.w),
                  child: Column(
                    children: [
                      Text(
                        'Speed: ${playbackSpeed.toStringAsFixed(1)}x',
                        style:
                            AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      SizedBox(height: 1.h),
                      SliderTheme(
                        data: SliderTheme.of(context).copyWith(
                          thumbShape: const RoundSliderThumbShape(
                              enabledThumbRadius: 12),
                          trackHeight: 6,
                          activeTrackColor:
                              AppTheme.lightTheme.colorScheme.primary,
                          inactiveTrackColor:
                              AppTheme.lightTheme.colorScheme.outline,
                          thumbColor: AppTheme.lightTheme.colorScheme.primary,
                          overlayColor: AppTheme.lightTheme.colorScheme.primary
                              .withValues(alpha: 0.2),
                        ),
                        child: Slider(
                          value: playbackSpeed,
                          min: 0.5,
                          max: 2.0,
                          divisions: 6,
                          onChanged: onSpeedChanged,
                          semanticFormatterCallback: (double value) {
                            return '${value.toStringAsFixed(1)}x speed';
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildControlButton({
    required String iconName,
    required VoidCallback onPressed,
    required double size,
    bool isPrimary = false,
    required String semanticLabel,
  }) {
    return Semantics(
      label: semanticLabel,
      button: true,
      child: Material(
        color: isPrimary
            ? AppTheme.lightTheme.colorScheme.primary
            : AppTheme.lightTheme.colorScheme.surface,
        borderRadius: BorderRadius.circular(size / 2),
        elevation: isPrimary ? 4 : 2,
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(size / 2),
          child: Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: isPrimary
                  ? null
                  : Border.all(
                      color: AppTheme.lightTheme.colorScheme.outline,
                      width: 2,
                    ),
            ),
            child: Center(
              child: CustomIconWidget(
                iconName: iconName,
                color: isPrimary
                    ? AppTheme.lightTheme.colorScheme.onPrimary
                    : AppTheme.lightTheme.colorScheme.primary,
                size: size * 0.4,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
