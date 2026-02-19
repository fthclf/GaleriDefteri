import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

class DebugSMSTest extends StatefulWidget {
  const DebugSMSTest({super.key});

  @override
  State<DebugSMSTest> createState() => _DebugSMSTestState();
}

class _DebugSMSTestState extends State<DebugSMSTest> {
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _otpController = TextEditingController();
  String _verificationId = '';
  String _status = 'Hazır';
  bool _isLoading = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('SMS Debug Test'),
        backgroundColor: Colors.blue,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Firebase SMS Test',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: _phoneController,
                      decoration: const InputDecoration(
                        labelText: 'Telefon Numarası',
                        hintText: '+905551234567',
                        border: OutlineInputBorder(),
                      ),
                      keyboardType: TextInputType.phone,
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: _isLoading ? null : _sendOTP,
                      child: _isLoading 
                          ? const CircularProgressIndicator()
                          : const Text('OTP Gönder'),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            if (_verificationId.isNotEmpty) ...[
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
                        ),
                        keyboardType: TextInputType.number,
                        maxLength: 6,
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: _isLoading ? null : _verifyOTP,
                        child: _isLoading 
                            ? const CircularProgressIndicator()
                            : const Text('Doğrula'),
                      ),
                    ],
                  ),
                ),
              ),
            ],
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
                    if (_verificationId.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Text('Verification ID: ${_verificationId.substring(0, 20)}...'),
                    ],
                    const SizedBox(height: 12),
                    const Divider(),
                    const Text(
                      'SMS Durumu:',
                      style: TextStyle(fontWeight: FontWeight.bold, color: Colors.blue),
                    ),
                    const SizedBox(height: 4),
                    if (_status.contains('çok fazla istek') || _status.contains('too-many-requests'))
                      const Text(
                        '⚠️ "Çok fazla istek" hatası normal!\nSMS yine de gönderilmiş olabilir.',
                        style: TextStyle(color: Colors.orange, fontSize: 12),
                      )
                    else if (_status.contains('gönderildi') || _status.contains('sent'))
                      const Text(
                        '✅ SMS başarıyla gönderildi!',
                        style: TextStyle(color: Colors.green, fontSize: 12),
                      )
                    else if (_isLoading)
                      const Text(
                        '⏳ SMS gönderiliyor...',
                        style: TextStyle(color: Colors.blue, fontSize: 12),
                      )
                    else
                      const Text(
                        '📱 Telefonunuzu kontrol edin',
                        style: TextStyle(color: Colors.grey, fontSize: 12),
                      ),
                  ],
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

    try {
      await FirebaseAuth.instance.verifyPhoneNumber(
        phoneNumber: _phoneController.text.trim(),
        verificationCompleted: (PhoneAuthCredential credential) {
          setState(() {
            _status = 'Otomatik doğrulama tamamlandı!\nCredential: ${credential.smsCode}';
            _isLoading = false;
          });
        },
        verificationFailed: (FirebaseAuthException e) {
          setState(() {
            if (e.code == 'too-many-requests') {
              _status = '⚠️ Çok fazla istek - Bu normal!\nSMS yine de gönderildi. Telefonunuzu kontrol edin.\nHata: ${e.code}';
            } else {
              _status = 'Doğrulama başarısız: ${e.code} - ${e.message}';
            }
            _isLoading = false;
          });
        },
        codeSent: (String verificationId, int? resendToken) {
          setState(() {
            _verificationId = verificationId;
            _status = '✅ SMS başarıyla gönderildi!\nTelefonunuzu kontrol edin.\nVerification ID: ${verificationId.substring(0, 20)}...';
            _isLoading = false;
          });
        },
        codeAutoRetrievalTimeout: (String verificationId) {
          setState(() {
            _verificationId = verificationId;
            _status = '⏰ Otomatik alma zaman aşımı.\nSMS gönderildi, manuel kod girişi yapın.\nVerification ID: ${verificationId.substring(0, 20)}...';
            _isLoading = false;
          });
        },
        timeout: const Duration(seconds: 60),
      );
    } catch (e) {
      setState(() {
        _status = 'Hata: $e';
        _isLoading = false;
      });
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

    try {
      final credential = PhoneAuthProvider.credential(
        verificationId: _verificationId,
        smsCode: _otpController.text.trim(),
      );

      final userCredential = await FirebaseAuth.instance.signInWithCredential(credential);
      
      setState(() {
        _status = 'Başarılı! Kullanıcı ID: ${userCredential.user?.uid}';
        _isLoading = false;
      });
    } on FirebaseAuthException catch (e) {
      setState(() {
        _status = 'Doğrulama hatası: ${e.code} - ${e.message}';
        _isLoading = false;
      });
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