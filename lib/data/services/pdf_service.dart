import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:pdf/pdf.dart';
import 'package:path_provider/path_provider.dart';
import 'package:syncfusion_flutter_pdf/pdf.dart' as sf;

/// Service for handling PDF operations
class PDFService {
  /// Pick a PDF file from the device
  Future<PlatformFile?> pickPDFFile() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf'],
        allowMultiple: false,
      );

      if (result != null && result.files.isNotEmpty) {
        return result.files.first;
      }
      return null;
    } catch (e) {
      throw PDFException('PDF dosyasi secilemedi: $e');
    }
  }

  /// Copy PDF to app's documents directory
  Future<String> copyToAppDirectory(PlatformFile file) async {
    try {
      final appDir = await getApplicationDocumentsDirectory();
      final pdfDir = Directory('${appDir.path}/pdfs');

      if (!await pdfDir.exists()) {
        await pdfDir.create(recursive: true);
      }

      final fileName = '${DateTime.now().millisecondsSinceEpoch}_${file.name}';
      final newPath = '${pdfDir.path}/$fileName';

      if (file.path != null) {
        final sourceFile = File(file.path!);
        await sourceFile.copy(newPath);
        return newPath;
      } else if (file.bytes != null) {
        final newFile = File(newPath);
        await newFile.writeAsBytes(file.bytes!);
        return newPath;
      }

      throw PDFException('PDF dosyasi kopyalanamadi');
    } catch (e) {
      if (e is PDFException) rethrow;
      throw PDFException('PDF kopyalanirken hata: $e');
    }
  }

  /// Extract text from PDF file
  Future<String> extractText(String filePath) async {
    try {
      final file = File(filePath);
      if (!await file.exists()) {
        throw PDFException('PDF dosyasi bulunamadi');
      }

      final bytes = await file.readAsBytes();
      final document = sf.PdfDocument(inputBytes: bytes);

      final textExtractor = sf.PdfTextExtractor(document);
      final text = textExtractor.extractText();

      document.dispose();

      if (text.isEmpty) {
        throw PDFException('PDF dosyasindan metin cikarilmadi. Dosya goruntu tabanli olabilir.');
      }

      return text;
    } catch (e) {
      if (e is PDFException) rethrow;
      throw PDFException('PDF metin cikarma hatasi: $e');
    }
  }

  /// Get PDF page count
  Future<int> getPageCount(String filePath) async {
    try {
      final file = File(filePath);
      if (!await file.exists()) {
        throw PDFException('PDF dosyasi bulunamadi');
      }

      final bytes = await file.readAsBytes();
      final document = sf.PdfDocument(inputBytes: bytes);
      final pageCount = document.pages.count;
      document.dispose();

      return pageCount;
    } catch (e) {
      if (e is PDFException) rethrow;
      throw PDFException('Sayfa sayisi alinamadi: $e');
    }
  }

  /// Get file size in bytes
  Future<int> getFileSize(String filePath) async {
    try {
      final file = File(filePath);
      if (!await file.exists()) {
        return 0;
      }
      return await file.length();
    } catch (e) {
      return 0;
    }
  }

  /// Delete PDF file
  Future<void> deleteFile(String filePath) async {
    try {
      final file = File(filePath);
      if (await file.exists()) {
        await file.delete();
      }
    } catch (e) {
      // Ignore delete errors
    }
  }
}

/// Custom exception for PDF errors
class PDFException implements Exception {
  final String message;

  PDFException(this.message);

  @override
  String toString() => message;
}
