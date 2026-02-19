import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';

class FirebaseAuthCheck extends StatefulWidget {
  const FirebaseAuthCheck({super.key});

  @override
  State<FirebaseAuthCheck> createState() => _FirebaseAuthCheckState();
}

class _FirebaseAuthCheckState extends State<FirebaseAuthCheck> {
  String _status = 'Firebase bağlantısı kontrol ediliyor...';
  bool _phoneAuthEnabled = false;

  @override
  void initState() {
    super.initState();
    _checkFirebaseAuth();
  }

  Future<void> _checkFirebaseAuth() async {
    try {
      // Firebase bağlantısını kontrol et
      final app = Firebase.app();
      setState(() {
        _status = 'Firebase bağlantısı: ✅ Başarılı\n';
        _status += 'Project ID: ${app.options.projectId}\n';
        _status += 'App ID: ${app.options.appId}\n\n';
      });

      // Phone Auth metodlarını kontrol et
      final auth = FirebaseAuth.instance;
      
      // Mevcut kullanıcıyı kontrol et
      final currentUser = auth.currentUser;
      setState(() {
        _status += 'Mevcut kullanıcı: ${currentUser?.uid ?? 'Yok'}\n\n';
      });

      // Phone Auth test et
      setState(() {
        _status += 'Phone Authentication test ediliyor...\n';
      });

      // Basit bir phone auth test
      await auth.verifyPhoneNumber(
        phoneNumber: '+905551234567', // Test numarası
        verificationCompleted: (PhoneAuthCredential credential) {
          setState(() {
            _status += '✅ Phone Auth: Etkin ve çalışıyor\n';
            _phoneAuthEnabled = true;
          });
        },
        verificationFailed: (FirebaseAuthException e) {
          setState(() {
            if (e.code == 'operation-not-allowed') {
              _status += '❌ Phone Auth: ETKİN DEĞİL!\n';
              _status += 'Firebase Console\'da Phone Sign-in metodunu etkinleştirin\n';
            } else if (e.code == 'too-many-requests') {
              _status += '⚠️ Phone Auth: Etkin ama çok fazla istek\n';
              _phoneAuthEnabled = true;
            } else {
              _status += '❌ Phone Auth Hatası: ${e.code}\n';
              _status += 'Mesaj: ${e.message}\n';
            }
          });
        },
        codeSent: (String verificationId, int? resendToken) {
          setState(() {
            _status += '✅ Phone Auth: Etkin ve SMS gönderildi\n';
            _phoneAuthEnabled = true;
          });
        },
        codeAutoRetrievalTimeout: (String verificationId) {
          setState(() {
            _status += '✅ Phone Auth: Etkin (timeout)\n';
            _phoneAuthEnabled = true;
          });
        },
        timeout: const Duration(seconds: 10),
      );

    } catch (e) {
      setState(() {
        _status += '❌ Hata: $e\n';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Firebase Auth Kontrol'),
        backgroundColor: _phoneAuthEnabled ? Colors.green : Colors.red,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              color: _phoneAuthEnabled ? Colors.green[50] : Colors.red[50],
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          _phoneAuthEnabled ? Icons.check_circle : Icons.error,
                          color: _phoneAuthEnabled ? Colors.green : Colors.red,
                          size: 32,
                        ),
                        const SizedBox(width: 12),
                        Text(
                          _phoneAuthEnabled ? 'Phone Auth Etkin' : 'Phone Auth Devre Dışı',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Kontrol Sonuçları:',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Expanded(
                        child: SingleChildScrollView(
                          child: Text(
                            _status,
                            style: const TextStyle(
                              fontFamily: 'monospace',
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            if (!_phoneAuthEnabled)
              Card(
                color: Colors.orange[50],
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Çözüm Adımları:',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 8),
                      const Text('1. Firebase Console\'a gidin'),
                      const Text('2. Authentication > Sign-in method'),
                      const Text('3. Phone seçeneğini Enable edin'),
                      const Text('4. google-services.json dosyasını yeniden indirin'),
                      const Text('5. Uygulamayı yeniden build edin'),
                    ],
                  ),
                ),
              ),
            ElevatedButton(
              onPressed: () {
                setState(() {
                  _status = 'Yeniden kontrol ediliyor...\n';
                  _phoneAuthEnabled = false;
                });
                _checkFirebaseAuth();
              },
              child: const Text('Yeniden Kontrol Et'),
            ),
          ],
        ),
      ),
    );
  }
}