import 'package:flutter/material.dart';
import '../../core/constants/design_system.dart';
import '../../core/constants/app_strings.dart';

/// Progress indicator for multi-step workflows
class MobileProgressIndicator extends StatelessWidget {
  final int currentStep;
  final int totalSteps;
  final List<String> stepLabels;
  final Color? activeColor;
  final Color? inactiveColor;

  const MobileProgressIndicator({
    super.key,
    required this.currentStep,
    required this.totalSteps,
    this.stepLabels = const [],
    this.activeColor,
    this.inactiveColor,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final activeCol = activeColor ?? theme.colorScheme.primary;
    final inactiveCol = inactiveColor ?? theme.colorScheme.outline;
    
    return Container(
      padding: const EdgeInsets.all(DesignSystem.spaceMD),
      child: Column(
        children: [
          // Progress bar
          Row(
            children: List.generate(totalSteps, (index) {
              final isActive = index < currentStep;
              final isCurrent = index == currentStep - 1;
              
              return Expanded(
                child: Container(
                  height: 4,
                  margin: EdgeInsets.only(
                    right: index < totalSteps - 1 ? DesignSystem.spaceSM : 0,
                  ),
                  decoration: BoxDecoration(
                    color: isActive || isCurrent ? activeCol : inactiveCol,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              );
            }),
          ),
          
          // Step labels if provided
          if (stepLabels.isNotEmpty) ...[
            const SizedBox(height: DesignSystem.spaceSM),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: List.generate(
                totalSteps.clamp(0, stepLabels.length),
                (index) {
                  final isActive = index < currentStep;
                  final isCurrent = index == currentStep - 1;
                  
                  return Expanded(
                    child: Text(
                      stepLabels[index],
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: isActive || isCurrent 
                            ? activeCol 
                            : theme.colorScheme.onSurfaceVariant,
                        fontWeight: isCurrent ? FontWeight.w600 : FontWeight.normal,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  );
                },
              ),
            ),
          ],
          
          // Step counter
          const SizedBox(height: DesignSystem.spaceSM),
          Text(
            '$currentStep / $totalSteps',
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

/// Loading overlay with message
class MobileLoadingOverlay extends StatelessWidget {
  final String message;
  final bool isVisible;
  final Widget child;

  const MobileLoadingOverlay({
    super.key,
    required this.message,
    required this.isVisible,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        child,
        if (isVisible)
          Container(
            color: Colors.black.withOpacity(0.5),
            child: Center(
              child: Container(
                padding: const EdgeInsets.all(DesignSystem.spaceLG),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surface,
                  borderRadius: BorderRadius.circular(DesignSystem.radiusMD),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const CircularProgressIndicator(),
                    const SizedBox(height: DesignSystem.spaceMD),
                    Text(
                      message,
                      style: Theme.of(context).textTheme.bodyMedium,
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// Success feedback animation
class MobileSuccessFeedback extends StatefulWidget {
  final String message;
  final VoidCallback? onComplete;
  final Duration duration;

  const MobileSuccessFeedback({
    super.key,
    required this.message,
    this.onComplete,
    this.duration = const Duration(seconds: 2),
  });

  @override
  State<MobileSuccessFeedback> createState() => _MobileSuccessFeedbackState();
}

class _MobileSuccessFeedbackState extends State<MobileSuccessFeedback>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );
    
    _scaleAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.elasticOut,
    ));
    
    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.0, 0.5),
    ));
    
    _controller.forward();
    
    // Auto-complete after duration
    Future.delayed(widget.duration, () {
      if (mounted) {
        widget.onComplete?.call();
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return Center(
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          return Transform.scale(
            scale: _scaleAnimation.value,
            child: Opacity(
              opacity: _fadeAnimation.value,
              child: Container(
                padding: const EdgeInsets.all(DesignSystem.spaceLG),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surface,
                  borderRadius: BorderRadius.circular(DesignSystem.radiusMD),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 60,
                      height: 60,
                      decoration: BoxDecoration(
                        color: DesignSystem.successGreen.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(30),
                      ),
                      child: const Icon(
                        Icons.check,
                        color: DesignSystem.successGreen,
                        size: 32,
                      ),
                    ),
                    const SizedBox(height: DesignSystem.spaceMD),
                    Text(
                      widget.message,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// Snackbar with Turkish styling
class MobileSnackBar {
  static void show(
    BuildContext context, {
    required String message,
    MobileSnackBarType type = MobileSnackBarType.info,
    Duration duration = const Duration(seconds: 3),
    String? actionLabel,
    VoidCallback? onAction,
  }) {
    final theme = Theme.of(context);
    Color backgroundColor;
    Color textColor;
    IconData icon;
    
    switch (type) {
      case MobileSnackBarType.success:
        backgroundColor = DesignSystem.successGreen;
        textColor = Colors.white;
        icon = Icons.check_circle;
        break;
      case MobileSnackBarType.error:
        backgroundColor = DesignSystem.criticalRed;
        textColor = Colors.white;
        icon = Icons.error;
        break;
      case MobileSnackBarType.warning:
        backgroundColor = DesignSystem.warningOrange;
        textColor = Colors.white;
        icon = Icons.warning;
        break;
      case MobileSnackBarType.info:
        backgroundColor = theme.colorScheme.inverseSurface;
        textColor = theme.colorScheme.onInverseSurface;
        icon = Icons.info;
        break;
    }
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(icon, color: textColor, size: 20),
            const SizedBox(width: DesignSystem.spaceSM),
            Expanded(
              child: Text(
                message,
                style: TextStyle(
                  color: textColor,
                  fontSize: DesignSystem.fontSizeMD,
                ),
              ),
            ),
          ],
        ),
        backgroundColor: backgroundColor,
        duration: duration,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(DesignSystem.radiusMD),
        ),
        action: actionLabel != null && onAction != null
            ? SnackBarAction(
                label: actionLabel,
                textColor: textColor,
                onPressed: onAction,
              )
            : null,
      ),
    );
  }
  
  static void showSuccess(BuildContext context, String message) {
    show(context, message: message, type: MobileSnackBarType.success);
  }
  
  static void showError(BuildContext context, String message) {
    show(context, message: message, type: MobileSnackBarType.error);
  }
  
  static void showWarning(BuildContext context, String message) {
    show(context, message: message, type: MobileSnackBarType.warning);
  }
  
  static void showInfo(BuildContext context, String message) {
    show(context, message: message, type: MobileSnackBarType.info);
  }
}

enum MobileSnackBarType { success, error, warning, info }

/// Confirmation dialog optimized for mobile
class MobileConfirmDialog extends StatelessWidget {
  final String title;
  final String message;
  final String confirmText;
  final String cancelText;
  final VoidCallback onConfirm;
  final VoidCallback? onCancel;
  final bool isDestructive;

  const MobileConfirmDialog({
    super.key,
    required this.title,
    required this.message,
    this.confirmText = AppStrings.yes,
    this.cancelText = AppStrings.no,
    required this.onConfirm,
    this.onCancel,
    this.isDestructive = false,
  });

  static Future<bool?> show(
    BuildContext context, {
    required String title,
    required String message,
    String confirmText = AppStrings.yes,
    String cancelText = AppStrings.no,
    bool isDestructive = false,
  }) {
    return showDialog<bool>(
      context: context,
      builder: (context) => MobileConfirmDialog(
        title: title,
        message: message,
        confirmText: confirmText,
        cancelText: cancelText,
        isDestructive: isDestructive,
        onConfirm: () => Navigator.of(context).pop(true),
        onCancel: () => Navigator.of(context).pop(false),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return AlertDialog(
      title: Text(title),
      content: Text(message),
      actions: [
        TextButton(
          onPressed: () {
            onCancel?.call();
            Navigator.of(context).pop(false);
          },
          child: Text(cancelText),
        ),
        FilledButton(
          onPressed: () {
            onConfirm();
            Navigator.of(context).pop(true);
          },
          style: isDestructive
              ? FilledButton.styleFrom(
                  backgroundColor: theme.colorScheme.error,
                  foregroundColor: theme.colorScheme.onError,
                )
              : null,
          child: Text(confirmText),
        ),
      ],
    );
  }
}

/// Quick action floating button with animation
class MobileQuickActionButton extends StatefulWidget {
  final List<QuickAction> actions;
  final IconData mainIcon;
  final String? tooltip;

  const MobileQuickActionButton({
    super.key,
    required this.actions,
    this.mainIcon = Icons.add,
    this.tooltip,
  });

  @override
  State<MobileQuickActionButton> createState() => _MobileQuickActionButtonState();
}

class _MobileQuickActionButtonState extends State<MobileQuickActionButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _expandAnimation;
  bool _isExpanded = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: DesignSystem.animationMedium,
      vsync: this,
    );
    _expandAnimation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOut,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _toggle() {
    setState(() {
      _isExpanded = !_isExpanded;
      if (_isExpanded) {
        _controller.forward();
      } else {
        _controller.reverse();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        // Action buttons
        ...widget.actions.asMap().entries.map((entry) {
          final index = entry.key;
          final action = entry.value;
          
          return AnimatedBuilder(
            animation: _expandAnimation,
            builder: (context, child) {
              final offset = (widget.actions.length - index) * 70.0;
              return Transform.translate(
                offset: Offset(0, offset * (1 - _expandAnimation.value)),
                child: Opacity(
                  opacity: _expandAnimation.value,
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: DesignSystem.spaceSM),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Label
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: DesignSystem.spaceSM,
                            vertical: DesignSystem.spaceXS,
                          ),
                          decoration: BoxDecoration(
                            color: Theme.of(context).colorScheme.surface,
                            borderRadius: BorderRadius.circular(DesignSystem.radiusSM),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.1),
                                blurRadius: 4,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Text(
                            action.label,
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ),
                        const SizedBox(width: DesignSystem.spaceSM),
                        // Action button
                        FloatingActionButton.small(
                          onPressed: () {
                            _toggle();
                            action.onPressed();
                          },
                          backgroundColor: action.backgroundColor,
                          foregroundColor: action.foregroundColor,
                          heroTag: 'quick_action_$index',
                          child: Icon(action.icon),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          );
        }).toList(),
        
        // Main button
        FloatingActionButton(
          onPressed: _toggle,
          tooltip: widget.tooltip,
          child: AnimatedRotation(
            turns: _isExpanded ? 0.125 : 0, // 45 degrees
            duration: DesignSystem.animationMedium,
            child: Icon(widget.mainIcon),
          ),
        ),
      ],
    );
  }
}

class QuickAction {
  final String label;
  final IconData icon;
  final VoidCallback onPressed;
  final Color? backgroundColor;
  final Color? foregroundColor;

  const QuickAction({
    required this.label,
    required this.icon,
    required this.onPressed,
    this.backgroundColor,
    this.foregroundColor,
  });
}