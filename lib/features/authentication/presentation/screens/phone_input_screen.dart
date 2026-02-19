import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/utils/input_formatters.dart';
import '../../domain/entities/user.dart';
import '../providers/auth_providers.dart';
import '../widgets/auth_button.dart';
import '../widgets/auth_text_field.dart';
import 'otp_verification_screen.dart';

class PhoneInputScreen extends ConsumerStatefulWidget {
  const PhoneInputScreen({super.key});

  @override
  ConsumerState<PhoneInputScreen> createState() => _PhoneInputScreenState();
}

class _PhoneInputScreenState extends ConsumerState<PhoneInputScreen> {
  final _phoneController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;
  String? _errorMessage;

  @override
  void dispose() {
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _sendOtp() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final phoneNumber = _phoneController.text.trim();
      User.validatePhoneNumber(phoneNumber);
      
      final formattedPhone = User.formatPhoneNumber(phoneNumber);
      final sendOtp = ref.read(sendOtpProvider);
      
      final result = await sendOtp(formattedPhone);
      
      result.fold(
        (failure) {
          setState(() {
            _errorMessage = _getErrorMessage(failure.toString());
            _isLoading = false;
          });
        },
        (_) {
          // Navigate to OTP verification screen
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (context) => OtpVerificationScreen(
                phoneNumber: formattedPhone,
              ),
            ),
          );
          setState(() {
            _isLoading = false;
          });
        },
      );
    } catch (e) {
      setState(() {
        _errorMessage = e.toString();
        _isLoading = false;
      });
    }
  }

  String _getErrorMessage(String error) {
    if (error.contains('network')) {
      return 'İnternet bağlantınızı kontrol edin';
    } else if (error.contains('rate-limit')) {
      return 'Çok fazla deneme yaptınız. Lütfen 15 dakika bekleyin';
    } else if (error.contains('invalid-phone')) {
      return 'Geçerli bir telefon numarası giriniz';
    }
    return 'Bir hata oluştu. Lütfen tekrar deneyin';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return Scaffold(
      backgroundColor: theme.colorScheme.surface,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 60),
                
                // Logo and title
                Icon(
                  Icons.directions_car,
                  size: 80,
                  color: theme.colorScheme.primary,
                ),
                const SizedBox(height: 24),
                
                Text(
                  'Galeri Pro',
                  style: theme.textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: theme.colorScheme.primary,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                
                Text(
                  'Galeri yönetiminizi kolaylaştırın',
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                  textAlign: TextAlign.center,
                ),
                
                const SizedBox(height: 60),
                
                // Phone input section
                Text(
                  'Telefon Numaranız',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 12),
                
                AuthTextField(
                  controller: _phoneController,
                  hintText: '5XX XXX XX XX',
                  prefixIcon: Icons.phone,
                  keyboardType: TextInputType.phone,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    TurkishPhoneFormatter(),
                  ],
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Telefon numarası gerekli';
                    }
                    try {
                      User.validatePhoneNumber(value);
                      return null;
                    } catch (e) {
                      return e.toString();
                    }
                  },
                  enabled: !_isLoading,
                ),
                
                const SizedBox(height: 24),
                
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
                  const SizedBox(height: 16),
                ],
                
                // Send OTP button
                AuthButton(
                  onPressed: _isLoading ? null : _sendOtp,
                  isLoading: _isLoading,
                  child: const Text(
                    'Doğrulama Kodu Gönder',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                
                const SizedBox(height: 16),
                
                // Debug button (development only)
                TextButton(
                  onPressed: () {
                    Navigator.of(context).pushNamed('/debug-sms');
                  },
                  child: Text(
                    'SMS Debug Test',
                    style: TextStyle(
                      color: theme.colorScheme.primary,
                      fontSize: 14,
                    ),
                  ),
                ),
                
                // Bypass button for too-many-requests error
                TextButton(
                  onPressed: () {
                    Navigator.of(context).pushNamed('/debug-bypass');
                  },
                  child: Text(
                    'Test Numarası ile Giriş',
                    style: TextStyle(
                      color: Colors.orange,
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                
                // Firebase Auth Check button
                TextButton(
                  onPressed: () {
                    Navigator.of(context).pushNamed('/firebase-check');
                  },
                  child: Text(
                    'Firebase Auth Kontrol',
                    style: TextStyle(
                      color: Colors.red,
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                
                // Advanced Debug button
                TextButton(
                  onPressed: () {
                    Navigator.of(context).pushNamed('/advanced-debug');
                  },
                  child: Text(
                    'Gelişmiş SMS Debug',
                    style: TextStyle(
                      color: Colors.purple,
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                
                const Spacer(),
                
                // Terms and privacy
                Text(
                  'Devam ederek Kullanım Şartları ve Gizlilik Politikası\'nı kabul etmiş olursunuz.',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}