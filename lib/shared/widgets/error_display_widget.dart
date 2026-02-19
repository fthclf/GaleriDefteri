import 'package:flutter/material.dart';
import '../../core/constants/design_system.dart';
import '../../core/constants/app_strings.dart';
import '../../core/services/error_handling_service.dart';

/// Widget for displaying user-friendly error messages
class ErrorDisplayWidget extends StatelessWidget {
  final String? error;
  final VoidCallback? onRetry;
  final bool showRetryButton;
  final EdgeInsets padding;
  final bool isCompact;

  const ErrorDisplayWidget({
    Key? key,
    this.error,
    this.onRetry,
    this.showRetryButton = true,
    this.padding = const EdgeInsets.all(16.0),
    this.isCompact = false,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    if (error == null || error!.isEmpty) {
      return const SizedBox.shrink();
    }

    final errorMessage = ErrorHandlingService.getErrorMessage(error);

    if (isCompact) {
      return _buildCompactError(context, errorMessage);
    }

    return _buildFullError(context, errorMessage);
  }

  Widget _buildCompactError(BuildContext context, String errorMessage) {
    final theme = Theme.of(context);
    final errorColor = theme.colorScheme.error;
    
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      margin: const EdgeInsets.symmetric(vertical: 4),
      decoration: BoxDecoration(
        color: errorColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: errorColor.withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Icon(
            Icons.error_outline,
            color: errorColor,
            size: 16,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              errorMessage,
              style: TextStyle(
                color: errorColor,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          if (showRetryButton && onRetry != null) ...[
            const SizedBox(width: 8),
            GestureDetector(
              onTap: onRetry,
              child: Icon(
                Icons.refresh,
                color: errorColor,
                size: 16,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildFullError(BuildContext context, String errorMessage) {
    final theme = Theme.of(context);
    final errorColor = theme.colorScheme.error;
    final textSecondary = theme.colorScheme.onSurfaceVariant;
    final primaryColor = theme.colorScheme.primary;
    
    return Container(
      padding: padding,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: errorColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: errorColor.withOpacity(0.3),
                width: 1,
              ),
            ),
            child: Column(
              children: [
                Icon(
                  Icons.error_outline,
                  color: errorColor,
                  size: 48,
                ),
                const SizedBox(height: 12),
                Text(
                  AppStrings.error,
                  style: TextStyle(
                    color: errorColor,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  errorMessage,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: textSecondary,
                    fontSize: 14,
                    height: 1.4,
                  ),
                ),
                if (showRetryButton && onRetry != null) ...[
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    onPressed: onRetry,
                    icon: const Icon(Icons.refresh),
                    label: const Text(AppStrings.retry),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryColor,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 12,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Widget for displaying validation errors in forms
class ValidationErrorWidget extends StatelessWidget {
  final String? error;
  final EdgeInsets padding;

  const ValidationErrorWidget({
    Key? key,
    this.error,
    this.padding = const EdgeInsets.only(top: 4, left: 12),
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    if (error == null || error!.isEmpty) {
      return const SizedBox.shrink();
    }

    final theme = Theme.of(context);
    final errorColor = theme.colorScheme.error;

    return Padding(
      padding: padding,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.error_outline,
            color: errorColor,
            size: 14,
          ),
          const SizedBox(width: 4),
          Expanded(
            child: Text(
              error!,
              style: TextStyle(
                color: errorColor,
                fontSize: 12,
                height: 1.3,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Widget for displaying network status and errors
class NetworkErrorWidget extends StatelessWidget {
  final bool isOnline;
  final String? error;
  final VoidCallback? onRetry;
  final bool showConnectionStatus;

  const NetworkErrorWidget({
    Key? key,
    required this.isOnline,
    this.error,
    this.onRetry,
    this.showConnectionStatus = true,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    if (isOnline && (error == null || error!.isEmpty)) {
      return const SizedBox.shrink();
    }

    final theme = Theme.of(context);
    final errorColor = theme.colorScheme.error;
    final warningColor = Colors.orange;

    return Container(
      padding: const EdgeInsets.all(12),
      margin: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: isOnline 
            ? errorColor.withOpacity(0.1)
            : warningColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: isOnline 
              ? errorColor.withOpacity(0.3)
              : warningColor.withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Icon(
                isOnline ? Icons.error_outline : Icons.wifi_off,
                color: isOnline ? errorColor : warningColor,
                size: 20,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  isOnline 
                      ? (error ?? AppStrings.unknownError)
                      : AppStrings.networkError,
                  style: TextStyle(
                    color: isOnline ? errorColor : warningColor,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              if (onRetry != null)
                IconButton(
                  onPressed: onRetry,
                  icon: Icon(
                    Icons.refresh,
                    color: isOnline ? errorColor : warningColor,
                    size: 20,
                  ),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(
                    minWidth: 32,
                    minHeight: 32,
                  ),
                ),
            ],
          ),
          if (!isOnline && showConnectionStatus) ...[
            const SizedBox(height: 8),
            Text(
              AppStrings.offlineMode,
              style: TextStyle(
                color: Colors.orange.shade700,
                fontSize: 12,
                fontStyle: FontStyle.italic,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Snackbar helper for showing error messages
class ErrorSnackBar {
  static void show(BuildContext context, String error, {VoidCallback? onRetry}) {
    final errorMessage = ErrorHandlingService.getErrorMessage(error);
    final theme = Theme.of(context);
    final errorColor = theme.colorScheme.error;
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(
              Icons.error_outline,
              color: Colors.white,
              size: 20,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                errorMessage,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                ),
              ),
            ),
          ],
        ),
        backgroundColor: errorColor,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
        action: onRetry != null
            ? SnackBarAction(
                label: AppStrings.retry,
                textColor: Colors.white,
                onPressed: onRetry,
              )
            : null,
        duration: const Duration(seconds: 4),
      ),
    );
  }

  static void showSuccess(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(
              Icons.check_circle_outline,
              color: Colors.white,
              size: 20,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                message,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                ),
              ),
            ),
          ],
        ),
        backgroundColor: DesignSystem.successGreen,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
        duration: const Duration(seconds: 3),
      ),
    );
  }

  static void showWarning(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(
              Icons.warning_outlined,
              color: Colors.white,
              size: 20,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                message,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                ),
              ),
            ),
          ],
        ),
        backgroundColor: Colors.orange,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
        duration: const Duration(seconds: 3),
      ),
    );
  }
}

/// Dialog helper for showing error dialogs
class ErrorDialog {
  static Future<void> show(
    BuildContext context,
    String error, {
    String? title,
    VoidCallback? onRetry,
    bool barrierDismissible = true,
  }) async {
    final errorMessage = ErrorHandlingService.getErrorMessage(error);
    final theme = Theme.of(context);
    final errorColor = theme.colorScheme.error;
    final textSecondary = theme.colorScheme.onSurfaceVariant;
    final primaryColor = theme.colorScheme.primary;
    
    return showDialog<void>(
      context: context,
      barrierDismissible: barrierDismissible,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          title: Row(
            children: [
              Icon(
                Icons.error_outline,
                color: errorColor,
                size: 24,
              ),
              const SizedBox(width: 8),
              Text(
                title ?? AppStrings.error,
                style: TextStyle(
                  color: errorColor,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          content: Text(
            errorMessage,
            style: TextStyle(
              color: textSecondary,
              fontSize: 14,
              height: 1.4,
            ),
          ),
          actions: [
            if (onRetry != null)
              TextButton(
                onPressed: () {
                  Navigator.of(context).pop();
                  onRetry();
                },
                child: Text(
                  AppStrings.retry,
                  style: TextStyle(
                    color: primaryColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(
                AppStrings.ok,
                style: TextStyle(
                  color: textSecondary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}