import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'dart:async';
import '../providers/auth_providers.dart';
import '../widgets/auth_button.dart';
import '../widgets/otp_input_field.dart';
import '../../domain/entities/user.dart';

class OtpVerificationScreen extends ConsumerStatefulWidget {
  final String phoneNumber;

  const OtpVerificationScreen({
    super.key,
    required this.phoneNumber,
  });

  @override
  ConsumerState<OtpVerificationScreen> createState() => _OtpVerificationScreenState();
}

class _OtpVerificationScreenState extends ConsumerState<OtpVerificationScreen> {
  final List<TextEditingController> _otpControllers = List.generate(
    6,
    (index) => TextEditingController(),
  );
  final List<FocusNode> _focusNodes = List.generate(
    6,
    (index) => FocusNode(),
  );

  bool _isLoading = false;
  bool _isResending = false;
  String? _errorMessage;
  int _resendCountdown = 0;
  Timer? _countdownTimer;
  int _attemptCount = 0;
  bool _isBlocked = false;
  int _blockCountdown = 0;

  @override
  void initState() {
    super.initState();
    _startResendCountdown();
  }

  @override
  void dispose() {
    for (final controller in _otpControllers) {
      controller.dispose();
    }
    for (final focusNode in _focusNodes) {
      focusNode.dispose();
    }
    _countdownTimer?.cancel();
    super.dispose();
  }

  void _startResendCountdown() {
    setState(() {
      _resendCountdown = 60;
    });
    
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        _resendCountdown--;
      });
      
      if (_resendCountdown <= 0) {
        timer.cancel();
      }
    });
  }

  void _startBlockCountdown() {
    setState(() {
      _isBlocked = true;
      _blockCountdown = 900; // 15 minutes
    });
    
    _countdownTimer?.cancel();
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        _blockCountdown--;
      });
      
      if (_blockCountdown <= 0) {
        setState(() {
          _isBlocked = false;
          _attemptCount = 0;
        });
        timer.cancel();
      }
    });
  }

  String get _otp => _otpControllers.map((c) => c.text).join();

  Future<void> _verifyOtp() async {
    if (_otp.length != 6) {
      setState(() {
        _errorMessage = 'Lütfen 6 haneli kodu tam olarak giriniz';
      });
      return;
    }

    if (_isBlocked) {
      setState(() {
        _errorMessage = 'Çok fazla yanlış deneme. ${_formatTime(_blockCountdown)} sonra tekrar deneyin';
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final verifyOtp = ref.read(verifyOtpProvider);
      final result = await verifyOtp(widget.phoneNumber, _otp);
      
      result.fold(
        (failure) {
          setState(() {
            _attemptCount++;
            _errorMessage = _getErrorMessage(failure.toString());
            _isLoading = false;
          });
          
          // Clear OTP fields on error
          for (final controller in _otpControllers) {
            controller.clear();
          }
          _focusNodes[0].requestFocus();
          
          // Block after 3 attempts
          if (_attemptCount >= 3) {
            _startBlockCountdown();
          }
        },
        (user) {
          // Success - navigate to main app
          Navigator.of(context).pushNamedAndRemoveUntil(
            '/dashboard',
            (route) => false,
          );
        },
      );
    } catch (e) {
      setState(() {
        _errorMessage = 'Beklenmeyen bir hata oluştu';
        _isLoading = false;
      });
    }
  }

  Future<void> _resendOtp() async {
    if (_resendCountdown > 0 || _isBlocked) return;

    setState(() {
      _isResending = true;
      _errorMessage = null;
    });

    try {
      final sendOtp = ref.read(sendOtpProvider);
      final result = await sendOtp(widget.phoneNumber);
      
      result.fold(
        (failure) {
          setState(() {
            _errorMessage = _getErrorMessage(failure.toString());
            _isResending = false;
          });
        },
        (_) {
          setState(() {
            _isResending = false;
          });
          _startResendCountdown();
          
          // Show success message
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Doğrulama kodu tekrar gönderildi'),
              backgroundColor: Colors.green,
            ),
          );
        },
      );
    } catch (e) {
      setState(() {
        _errorMessage = 'Kod gönderilemedi. Lütfen tekrar deneyin';
        _isResending = false;
      });
    }
  }

  String _getErrorMessage(String error) {
    if (error.contains('invalid-verification-code')) {
      return 'Geçersiz doğrulama kodu';
    } else if (error.contains('code-expired')) {
      return 'Doğrulama kodu süresi dolmuş. Yeni kod isteyin';
    } else if (error.contains('network')) {
      return 'İnternet bağlantınızı kontrol edin';
    } else if (error.contains('rate-limit')) {
      return 'Çok fazla deneme yaptınız';
    }
    return 'Doğrulama başarısız. Lütfen tekrar deneyin';
  }

  String _formatTime(int seconds) {
    final minutes = seconds ~/ 60;
    final remainingSeconds = seconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${remainingSeconds.toString().padLeft(2, '0')}';
  }

  String _formatPhoneNumber(String phoneNumber) {
    if (phoneNumber.startsWith('+90')) {
      final number = phoneNumber.substring(3);
      if (number.length == 10) {
        return '${number.substring(0, 3)} ${number.substring(3, 6)} ${number.substring(6, 8)} ${number.substring(8)}';
      }
    }
    return phoneNumber;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return Scaffold(
      backgroundColor: theme.colorScheme.surface,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 20),
              
              // Title and description
              Text(
                'Doğrulama Kodu',
                style: theme.textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              
              RichText(
                textAlign: TextAlign.center,
                text: TextSpan(
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                  children: [
                    const TextSpan(text: '6 haneli doğrulama kodu '),
                    TextSpan(
                      text: _formatPhoneNumber(widget.phoneNumber),
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: theme.colorScheme.primary,
                      ),
                    ),
                    const TextSpan(text: ' numarasına gönderildi'),
                  ],
                ),
              ),
              
              const SizedBox(height: 40),
              
              // OTP input fields
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: List.generate(6, (index) {
                  return SizedBox(
                    width: 45,
                    child: OtpInputField(
                      controller: _otpControllers[index],
                      focusNode: _focusNodes[index],
                      onChanged: (value) {
                        if (value.isNotEmpty && index < 5) {
                          _focusNodes[index + 1].requestFocus();
                        } else if (value.isEmpty && index > 0) {
                          _focusNodes[index - 1].requestFocus();
                        }
                        
                        // Auto-verify when all fields are filled
                        if (_otp.length == 6) {
                          _verifyOtp();
                        }
                        
                        // Clear error when user starts typing
                        if (_errorMessage != null) {
                          setState(() {
                            _errorMessage = null;
                          });
                        }
                      },
                      enabled: !_isLoading && !_isBlocked,
                    ),
                  );
                }),
              ),
              
              const SizedBox(height: 32),
              
              // Error message
              if (_errorMessage != null) ...[
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.errorContainer,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.error_outline,
                        color: theme.colorScheme.error,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _errorMessage!,
                          style: TextStyle(
                            color: theme.colorScheme.error,
                            fontSize: 14,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
              ],
              
              // Block message
              if (_isBlocked) ...[
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.errorContainer,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Column(
                    children: [
                      Icon(
                        Icons.block,
                        color: theme.colorScheme.error,
                        size: 24,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Çok fazla yanlış deneme',
                        style: TextStyle(
                          color: theme.colorScheme.error,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        '${_formatTime(_blockCountdown)} sonra tekrar deneyin',
                        style: TextStyle(
                          color: theme.colorScheme.error,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
              ],
              
              // Verify button
              AuthButton(
                onPressed: (_isLoading || _isBlocked || _otp.length != 6) ? null : _verifyOtp,
                isLoading: _isLoading,
                child: const Text(
                  'Doğrula',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              
              const SizedBox(height: 24),
              
              // Resend code section
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'Kod gelmedi mi? ',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  if (_resendCountdown > 0)
                    Text(
                      '${_resendCountdown}s sonra tekrar gönder',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    )
                  else
                    TextButton(
                      onPressed: _isResending || _isBlocked ? null : _resendOtp,
                      child: _isResending
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Text(
                              'Tekrar Gönder',
                              style: TextStyle(fontWeight: FontWeight.w600),
                            ),
                    ),
                ],
              ),
              
              const Spacer(),
              
              // Attempt counter
              if (_attemptCount > 0 && !_isBlocked) ...[
                Text(
                  'Kalan deneme hakkı: ${3 - _attemptCount}',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}