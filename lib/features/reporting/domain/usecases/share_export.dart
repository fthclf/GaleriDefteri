import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/export_data.dart';
import '../repositories/export_repository.dart';

/// Use case for sharing exported files
/// Requirements: 9.3 - Implement export scheduling and sharing
class ShareExportUseCase {
  final ExportRepository repository;

  ShareExportUseCase(this.repository);

  /// Shares an exported file via email
  Future<Either<Failure, void>> shareViaEmail(
    String filePath,
    String emailRecipient,
    {String? message}
  ) async {
    try {
      final shareOptions = ShareOptions(
        methods: [ShareMethod.email],
        emailRecipient: emailRecipient,
        message: message ?? 'Galeri Pro veri dışa aktarımı ektedir.',
      );

      return await repository.shareExportedFile(filePath, shareOptions);
    } catch (e) {
      return Left(ServerFailure());
    }
  }

  /// Shares an exported file via WhatsApp
  Future<Either<Failure, void>> shareViaWhatsApp(
    String filePath,
    {String? message}
  ) async {
    try {
      final shareOptions = ShareOptions(
        methods: [ShareMethod.whatsapp],
        message: message ?? 'Galeri Pro veri dışa aktarımı',
      );

      return await repository.shareExportedFile(filePath, shareOptions);
    } catch (e) {
      return Left(ServerFailure());
    }
  }

  /// Shares an exported file via Telegram
  Future<Either<Failure, void>> shareViaTelegram(
    String filePath,
    {String? message}
  ) async {
    try {
      final shareOptions = ShareOptions(
        methods: [ShareMethod.telegram],
        message: message ?? 'Galeri Pro veri dışa aktarımı',
      );

      return await repository.shareExportedFile(filePath, shareOptions);
    } catch (e) {
      return Left(ServerFailure());
    }
  }

  /// Saves exported file to Google Drive
  Future<Either<Failure, void>> saveToGoogleDrive(String filePath) async {
    try {
      final shareOptions = ShareOptions(
        methods: [ShareMethod.googleDrive],
      );

      return await repository.shareExportedFile(filePath, shareOptions);
    } catch (e) {
      return Left(ServerFailure());
    }
  }

  /// Saves exported file to Dropbox
  Future<Either<Failure, void>> saveToDropbox(String filePath) async {
    try {
      final shareOptions = ShareOptions(
        methods: [ShareMethod.dropbox],
      );

      return await repository.shareExportedFile(filePath, shareOptions);
    } catch (e) {
      return Left(ServerFailure());
    }
  }

  /// Saves exported file locally
  Future<Either<Failure, void>> saveLocally(String filePath) async {
    try {
      final shareOptions = ShareOptions(
        methods: [ShareMethod.localSave],
      );

      return await repository.shareExportedFile(filePath, shareOptions);
    } catch (e) {
      return Left(ServerFailure());
    }
  }

  /// Shares file using multiple methods
  Future<Either<Failure, void>> shareMultiple(
    String filePath,
    List<ShareMethod> methods,
    {String? emailRecipient, String? message}
  ) async {
    try {
      final shareOptions = ShareOptions(
        methods: methods,
        emailRecipient: emailRecipient,
        message: message,
      );

      return await repository.shareExportedFile(filePath, shareOptions);
    } catch (e) {
      return Left(ServerFailure());
    }
  }

  /// Shares file with password protection
  Future<Either<Failure, void>> shareWithPassword(
    String filePath,
    ShareMethod method,
    {String? emailRecipient, String? message}
  ) async {
    try {
      final shareOptions = ShareOptions(
        methods: [method],
        emailRecipient: emailRecipient,
        message: message,
        includePassword: true,
      );

      return await repository.shareExportedFile(filePath, shareOptions);
    } catch (e) {
      return Left(ServerFailure());
    }
  }

  /// Gets available share methods
  Future<Either<Failure, List<ShareMethod>>> getAvailableShareMethods() async {
    try {
      // Return all available share methods
      // In a real implementation, you'd check which apps are installed
      return Right([
        ShareMethod.email,
        ShareMethod.whatsapp,
        ShareMethod.telegram,
        ShareMethod.googleDrive,
        ShareMethod.dropbox,
        ShareMethod.localSave,
      ]);
    } catch (e) {
      return Left(ServerFailure());
    }
  }

  /// Validates share options
  Future<Either<Failure, bool>> validateShareOptions(ShareOptions options) async {
    try {
      // Validate email recipient if email method is selected
      if (options.methods.contains(ShareMethod.email)) {
        if (options.emailRecipient == null || options.emailRecipient!.isEmpty) {
          return Right(false);
        }
        
        // Basic email validation
        final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
        if (!emailRegex.hasMatch(options.emailRecipient!)) {
          return Right(false);
        }
      }

      // Validate that at least one method is selected
      if (options.methods.isEmpty) {
        return Right(false);
      }

      return Right(true);
    } catch (e) {
      return Left(ServerFailure());
    }
  }

  /// Creates default share options for quick sharing
  ShareOptions createDefaultShareOptions(ShareMethod method) {
    return ShareOptions(
      methods: [method],
      message: 'Galeri Pro veri dışa aktarımı',
    );
  }

  /// Creates email share options with Turkish template
  ShareOptions createEmailShareOptions(String recipient) {
    return ShareOptions(
      methods: [ShareMethod.email],
      emailRecipient: recipient,
      message: '''
Merhaba,

Galeri Pro uygulamasından dışa aktarılan veri dosyası ektedir.

Bu dosya aşağıdaki bilgileri içermektedir:
- Araç bilgileri
- Müşteri bilgileri  
- Satış raporları

İyi çalışmalar,
Galeri Pro
''',
    );
  }

  /// Creates WhatsApp share options with Turkish message
  ShareOptions createWhatsAppShareOptions() {
    return ShareOptions(
      methods: [ShareMethod.whatsapp],
      message: '''
📊 *Galeri Pro Veri Dışa Aktarımı*

Galeri verileriniz hazır!
📁 Araç bilgileri
👥 Müşteri bilgileri
📈 Satış raporları

#GaleriPro #VeriDışaAktarım
''',
    );
  }
}