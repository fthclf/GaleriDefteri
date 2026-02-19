import 'package:flutter/material.dart';
import '../../core/constants/design_system.dart';

/// Mobile-optimized button with large touch targets and visual feedback
class MobileButton extends StatelessWidget {
  final VoidCallback? onPressed;
  final Widget child;
  final bool isLoading;
  final MobileButtonType type;
  final MobileButtonSize size;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final IconData? icon;
  final bool fullWidth;

  const MobileButton({
    super.key,
    required this.onPressed,
    required this.child,
    this.isLoading = false,
    this.type = MobileButtonType.filled,
    this.size = MobileButtonSize.medium,
    this.backgroundColor,
    this.foregroundColor,
    this.icon,
    this.fullWidth = true,
  });

  const MobileButton.primary({
    super.key,
    required this.onPressed,
    required this.child,
    this.isLoading = false,
    this.size = MobileButtonSize.medium,
    this.icon,
    this.fullWidth = true,
  }) : type = MobileButtonType.filled,
       backgroundColor = null,
       foregroundColor = null;

  const MobileButton.secondary({
    super.key,
    required this.onPressed,
    required this.child,
    this.isLoading = false,
    this.size = MobileButtonSize.medium,
    this.icon,
    this.fullWidth = true,
  }) : type = MobileButtonType.outlined,
       backgroundColor = null,
       foregroundColor = null;

  const MobileButton.text({
    super.key,
    required this.onPressed,
    required this.child,
    this.isLoading = false,
    this.size = MobileButtonSize.medium,
    this.icon,
    this.fullWidth = false,
  }) : type = MobileButtonType.text,
       backgroundColor = null,
       foregroundColor = null;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final height = _getHeight();
    final padding = _getPadding();
    
    Widget buttonChild = isLoading
        ? SizedBox(
            height: 20,
            width: 20,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              valueColor: AlwaysStoppedAnimation<Color>(
                foregroundColor ?? theme.colorScheme.onPrimary,
              ),
            ),
          )
        : _buildButtonContent();

    final buttonWidget = switch (type) {
      MobileButtonType.filled => FilledButton(
          onPressed: isLoading ? null : onPressed,
          style: FilledButton.styleFrom(
            minimumSize: Size(fullWidth ? double.infinity : 0, height),
            padding: padding,
            backgroundColor: backgroundColor,
            foregroundColor: foregroundColor,
          ),
          child: buttonChild,
        ),
      MobileButtonType.outlined => OutlinedButton(
          onPressed: isLoading ? null : onPressed,
          style: OutlinedButton.styleFrom(
            minimumSize: Size(fullWidth ? double.infinity : 0, height),
            padding: padding,
            foregroundColor: foregroundColor ?? theme.colorScheme.primary,
          ),
          child: buttonChild,
        ),
      MobileButtonType.text => TextButton(
          onPressed: isLoading ? null : onPressed,
          style: TextButton.styleFrom(
            minimumSize: Size(0, height),
            padding: padding,
            foregroundColor: foregroundColor ?? theme.colorScheme.primary,
          ),
          child: buttonChild,
        ),
    };

    return AnimatedContainer(
      duration: DesignSystem.animationFast,
      child: buttonWidget,
    );
  }

  Widget _buildButtonContent() {
    if (icon != null) {
      return Row(
        mainAxisSize: fullWidth ? MainAxisSize.max : MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: _getIconSize()),
          const SizedBox(width: DesignSystem.spaceSM),
          Flexible(child: child),
        ],
      );
    }
    return child;
  }

  double _getHeight() {
    return switch (size) {
      MobileButtonSize.small => DesignSystem.minTouchTarget,
      MobileButtonSize.medium => DesignSystem.buttonHeight,
      MobileButtonSize.large => DesignSystem.largeButtonHeight,
    };
  }

  EdgeInsets _getPadding() {
    return switch (size) {
      MobileButtonSize.small => const EdgeInsets.symmetric(
          horizontal: DesignSystem.spaceMD,
          vertical: DesignSystem.spaceSM,
        ),
      MobileButtonSize.medium => const EdgeInsets.symmetric(
          horizontal: DesignSystem.spaceLG,
          vertical: DesignSystem.spaceSM,
        ),
      MobileButtonSize.large => const EdgeInsets.symmetric(
          horizontal: DesignSystem.spaceXL,
          vertical: DesignSystem.spaceMD,
        ),
    };
  }

  double _getIconSize() {
    return switch (size) {
      MobileButtonSize.small => 16,
      MobileButtonSize.medium => 20,
      MobileButtonSize.large => 24,
    };
  }
}

enum MobileButtonType { filled, outlined, text }
enum MobileButtonSize { small, medium, large }

/// Floating action button optimized for single-handed use
class MobileFloatingActionButton extends StatelessWidget {
  final VoidCallback onPressed;
  final Widget child;
  final String? tooltip;
  final bool mini;

  const MobileFloatingActionButton({
    super.key,
    required this.onPressed,
    required this.child,
    this.tooltip,
    this.mini = false,
  });

  @override
  Widget build(BuildContext context) {
    return Positioned(
      right: DesignSystem.spaceMD,
      bottom: DesignSystem.thumbReachZone - 80, // Within thumb reach
      child: FloatingActionButton(
        onPressed: onPressed,
        tooltip: tooltip,
        mini: mini,
        child: child,
      ),
    );
  }
}

/// Icon button with proper touch targets
class MobileIconButton extends StatelessWidget {
  final VoidCallback? onPressed;
  final IconData icon;
  final String? tooltip;
  final Color? color;
  final double? size;
  final bool showBackground;

  const MobileIconButton({
    super.key,
    required this.onPressed,
    required this.icon,
    this.tooltip,
    this.color,
    this.size,
    this.showBackground = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    final iconButton = IconButton(
      onPressed: onPressed,
      icon: Icon(
        icon,
        color: color,
        size: size ?? 24,
      ),
      tooltip: tooltip,
      style: IconButton.styleFrom(
        minimumSize: const Size(
          DesignSystem.iconButtonSize,
          DesignSystem.iconButtonSize,
        ),
        backgroundColor: showBackground 
            ? theme.colorScheme.surfaceVariant.withOpacity(0.5)
            : null,
      ),
    );

    return iconButton;
  }
}