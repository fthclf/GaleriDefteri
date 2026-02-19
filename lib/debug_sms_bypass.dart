import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'features/authentication/presentation/providers/auth_providers.dart';
import 'features/dashboard/presentation/screens/main_navigation_screen.dart';

class DebugSMSBypass extends ConsumerStatefulWidget {
  const DebugSMSBypass({super.key});

  @override
  ConsumerState<DebugSMSBypass> createState() => _DebugSMSBypassState();
}

class _DebugSMSBypassState extends ConsumerState<DebugSMSBypass> {
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _otpController = TextEditingController(text: '123456');
  bool _isLoading = false;
  String _status = 'Test numarası ile giriş yapın';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Test Girişi'),
        backgroundColor: Colors.orange,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              color: Colors.orange[50],
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.warning, color: Colors.orange, size: 32),
                    const SizedBox(height: 8),
                    const Text(
                      'Geliştirme Modu',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Firebase "too-many-requests" hatası nedeniyle test numarası kullanıyoruz.',
                      style: TextStyle(fontSize: 14),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Test Telefon Numarası',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: _phoneController,
                      decoration: const InputDecoration(
                        labelText: 'Telefon Numarası',
                        hintText: '+905551234567',
                        border: OutlineInputBorder(),
                        helperText: 'Firebase Console\'da test numarası olarak eklenmiş olmalı',
                      ),
                      keyboardType: TextInputType.phone,
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: _otpController,
                      decoration: const InputDecoration(
                        labelText: 'Test OTP Kodu',
                        hintText: '123456',
                        border: OutlineInputBorder(),
                        helperText: 'Firebase Console\'da belirlediğiniz test kodu',
                      ),
                      keyboardType: TextInputType.number,
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: _isLoading ? null : _testLogin,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.orange,
                        foregroundColor: Colors.white,
                      ),
                      child: _isLoading 
                          ? const CircularProgressIndicator(color: Colors.white)
                          : const Text('Test Girişi Yap'),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Card(
              color: Colors.grey[100],
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Durum:',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    Text(_status),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Card(
              color: Colors.blue[50],
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Firebase Console Ayarları:',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    const Text('1. Authentication > Sign-in method > Phone'),
                    const Text('2. Test phone numbers kısmına:'),
                    const Text('   Telefon: +905551234567'),
                    const Text('   Kod: 123456'),
                    const Text('3. Add butonuna tıklayın'),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _testLogin() async {
    if (_phoneController.text.trim().isEmpty) {
      setState(() {
        _status = 'Hata: Telefon numarası boş';
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _status = 'Test girişi yapılıyor...';
    });

    try {
      final phoneNumber = _phoneController.text.trim();
      final otp = _otpController.text.trim();
      
      // Send OTP first
      final sendOtp = ref.read(sendOtpProvider);
      final sendResult = await sendOtp(phoneNumber);
      
      await sendResult.fold(
        (failure) async {
          setState(() {
            _status = 'OTP gönderme hatası: ${failure.toString()}';
            _isLoading = false;
          });
        },
        (_) async {
          // Wait a bit then verify
          await Future.delayed(const Duration(seconds: 1));
          
          final verifyOtp = ref.read(verifyOtpProvider);
          final verifyResult = await verifyOtp(phoneNumber, otp);
          
          verifyResult.fold(
            (failure) {
              setState(() {
                _status = 'Doğrulama hatası: ${failure.toString()}';
                _isLoading = false;
              });
            },
            (user) {
              setState(() {
                _status = 'Başarılı! Kullanıcı: ${user.phoneNumber}';
                _isLoading = false;
              });
              
              // Navigate to main app
              Navigator.of(context).pushReplacement(
                MaterialPageRoute(
                  builder: (context) => const MainNavigationScreen(),
                ),
              );
            },
          );
        },
      );
    } catch (e) {
      setState(() {
        _status = 'Hata: $e';
        _isLoading = false;
      });
    }
  }

  @override
  void dispose() {
    _phoneController.dispose();
    _otpController.dispose();
    super.dispose();
  }
}