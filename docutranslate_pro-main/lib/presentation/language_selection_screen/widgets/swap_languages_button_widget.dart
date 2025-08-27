import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class SwapLanguagesButtonWidget extends StatefulWidget {
  final VoidCallback onSwap;
  final bool isEnabled;

  const SwapLanguagesButtonWidget({
    Key? key,
    required this.onSwap,
    this.isEnabled = true,
  }) : super(key: key);

  @override
  State<SwapLanguagesButtonWidget> createState() =>
      _SwapLanguagesButtonWidgetState();
}

class _SwapLanguagesButtonWidgetState extends State<SwapLanguagesButtonWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _rotationAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _rotationAnimation = Tween<double>(
      begin: 0.0,
      end: 0.5,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    ));
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _handleSwap() {
    if (!widget.isEnabled) return;

    _animationController.forward().then((_) {
      _animationController.reset();
      widget.onSwap();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.symmetric(vertical: 2.h),
      child: Center(
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: _handleSwap,
            borderRadius: BorderRadius.circular(28),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 14.w,
              height: 14.w,
              decoration: BoxDecoration(
                color: widget.isEnabled
                    ? AppTheme.lightTheme.primaryColor
                    : AppTheme.lightTheme.colorScheme.outline
                        .withValues(alpha: 0.3),
                shape: BoxShape.circle,
                boxShadow: widget.isEnabled
                    ? [
                        BoxShadow(
                          color: AppTheme.lightTheme.primaryColor
                              .withValues(alpha: 0.3),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ]
                    : [],
              ),
              child: AnimatedBuilder(
                animation: _rotationAnimation,
                builder: (context, child) {
                  return Transform.rotate(
                    angle: _rotationAnimation.value * 3.14159,
                    child: CustomIconWidget(
                      iconName: 'swap_vert',
                      size: 24,
                      color: widget.isEnabled
                          ? Colors.white
                          : AppTheme.lightTheme.colorScheme.onSurfaceVariant
                              .withValues(alpha: 0.5),
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}
