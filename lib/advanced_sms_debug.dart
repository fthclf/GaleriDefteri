import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AdvancedSMSDebug extends StatefulWidget {
  const AdvancedSMSDebug({super.key});

  @override
  State<AdvancedSMSDebug> createState() => _AdvancedSMSDebugState();
}

class _AdvancedSMSDebugState extends State<AdvancedSMSDebug> {
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _otpController = TextEditingController();
  String _verificationId = '';
  String _status = 'Hazır';
  bool _isLoading = false;
  List<String> _logs = [];

  void _addLog(String message) {
    setState(() {
      _logs.add('${DateTime.now().toString().substring(11, 19)}: $message');
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Gelişmiş SMS Debug'),
        backgroundColor: Colors.purple,
        actions: [
          IconButton(
            icon: const Icon(Icons.clear),
            onPressed: () {
              setState(() {
                _logs.clear();
                _status = 'Loglar temizlendi';
              });
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Phone input
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'SMS Test',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: _phoneController,
                      decoration: const InputDecoration(
                        labelText: 'Telefon Numarası',
                        hintText: '+905551234567',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.phone),
                      ),
                      keyboardType: TextInputType.phone,
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton(
                            onPressed: _isLoading ? null : _sendOTP,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.purple,
                              foregroundColor: Colors.white,
                            ),
                            child: _isLoading 
                                ? const CircularProgressIndicator(color: Colors.white)
                                : const Text('OTP Gönder'),
                          ),
                        ),
                        const SizedBox(width: 8),
                        ElevatedButton(
                          onPressed: _testWithTestNumber,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.orange,
                            foregroundColor: Colors.white,
                          ),
                          child: const Text('Test No'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            
            // OTP verification
            if (_verificationId.isNotEmpty) ...[
              const SizedBox(height: 16),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'OTP Doğrulama',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 16),
                      TextField(
                        controller: _otpController,
                        decoration: const InputDecoration(
                          labelText: 'Doğrulama Kodu',
                          hintText: '123456',
                          border: OutlineInputBorder(),
                          prefixIcon: Icon(Icons.security),
                        ),
                        keyboardType: TextInputType.number,
                        maxLength: 6,
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: _isLoading ? null : _verifyOTP,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                          foregroundColor: Colors.white,
                        ),
                        child: _isLoading 
                            ? const CircularProgressIndicator(color: Colors.white)
                            : const Text('Doğrula'),
                      ),
                    ],
                  ),
                ),
              ),
            ],
            
            // Status
            const SizedBox(height: 16),
            Card(
              color: Colors.blue[50],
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
            
            // Logs
            const SizedBox(height: 16),
            const Text(
              'Debug Logları:',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: ListView.builder(
                    itemCount: _logs.length,
                    itemBuilder: (context, index) {
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 2.0),
                        child: Text(
                          _logs[index],
                          style: const TextStyle(
                            fontFamily: 'monospace',
                            fontSize: 12,
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _sendOTP() async {
    if (_phoneController.text.trim().isEmpty) {
      setState(() {
        _status = 'Hata: Telefon numarası boş';
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _status = 'OTP gönderiliyor...';
    });

    _addLog('OTP gönderimi başlatıldı: ${_phoneController.text}');

    try {
      await FirebaseAuth.instance.verifyPhoneNumber(
        phoneNumber: _phoneController.text.trim(),
        verificationCompleted: (PhoneAuthCredential credential) {
          _addLog('✅ Otomatik doğrulama tamamlandı');
          setState(() {
            _status = '✅ Otomatik doğrulama tamamlandı!';
            _isLoading = false;
          });
        },
        verificationFailed: (FirebaseAuthException e) {
          _addLog('❌ Doğrulama başarısız: ${e.code} - ${e.message}');
          setState(() {
            _status = '❌ Doğrulama başarısız: ${e.code}';
            _isLoading = false;
          });
        },
        codeSent: (String verificationId, int? resendToken) {
          _addLog('📱 SMS gönderildi - Verification ID: ${verificationId.substring(0, 20)}...');
          setState(() {
            _verificationId = verificationId;
            _status = '📱 SMS gönderildi! Telefonunuzu kontrol edin.';
            _isLoading = false;
          });
        },
        codeAutoRetrievalTimeout: (String verificationId) {
          _addLog('⏰ Otomatik alma zaman aşımı');
          setState(() {
            _verificationId = verificationId;
            _status = '⏰ Zaman aşımı - Manuel kod girişi gerekli';
            _isLoading = false;
          });
        },
        timeout: const Duration(seconds: 60),
      );
    } catch (e) {
      _addLog('💥 Hata: $e');
      setState(() {
        _status = 'Hata: $e';
        _isLoading = false;
      });
    }
  }

  Future<void> _testWithTestNumber() async {
    _addLog('🧪 Test numarası ile deneme başlatıldı');
    setState(() {
      _phoneController.text = '+905551234567';
      _otpController.text = '123456';
    });
    
    await _sendOTP();
    
    // Wait a bit then try to verify
    await Future.delayed(const Duration(seconds: 2));
    if (_verificationId.isNotEmpty) {
      await _verifyOTP();
    }
  }

  Future<void> _verifyOTP() async {
    if (_otpController.text.trim().isEmpty) {
      setState(() {
        _status = 'Hata: OTP kodu boş';
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _status = 'OTP doğrulanıyor...';
    });

    _addLog('🔐 OTP doğrulama başlatıldı: ${_otpController.text}');

    try {
      final credential = PhoneAuthProvider.credential(
        verificationId: _verificationId,
        smsCode: _otpController.text.trim(),
      );

      final userCredential = await FirebaseAuth.instance.signInWithCredential(credential);
      
      _addLog('🎉 Başarılı giriş! User ID: ${userCredential.user?.uid}');
      setState(() {
        _status = '🎉 Başarılı! Kullanıcı: ${userCredential.user?.phoneNumber}';
        _isLoading = false;
      });
    } on FirebaseAuthException catch (e) {
      _addLog('❌ Doğrulama hatası: ${e.code} - ${e.message}');
      setState(() {
        _status = '❌ Doğrulama hatası: ${e.code}';
        _isLoading = false;
      });
    } catch (e) {
      _addLog('💥 Hata: $e');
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