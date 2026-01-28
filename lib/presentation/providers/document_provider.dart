import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';

import '../../core/constants/app_constants.dart';
import '../../data/models/document.dart';
import '../../data/services/pdf_service.dart';
import 'exam_provider.dart';

const _uuid = Uuid();

/// Provider for the documents Hive box
final documentsBoxProvider = Provider<Box<Document>>((ref) {
  return Hive.box<Document>(AppConstants.documentsBox);
});

/// Provider for PDF service
final pdfServiceProvider = Provider<PDFService>((ref) {
  return PDFService();
});

/// Provider for all documents
final allDocumentsProvider = StreamProvider<List<Document>>((ref) async* {
  final box = ref.watch(documentsBoxProvider);

  // Initial load
  yield box.values.toList()..sort((a, b) => b.uploadedAt.compareTo(a.uploadedAt));

  // Listen for changes
  await for (final _ in box.watch()) {
    yield box.values.toList()..sort((a, b) => b.uploadedAt.compareTo(a.uploadedAt));
  }
});

/// Provider for documents by exam ID
final documentsByExamProvider = StreamProvider.family<List<Document>, String>((ref, examId) async* {
  final box = ref.watch(documentsBoxProvider);

  // Initial load
  yield box.values.where((d) => d.examId == examId).toList()
    ..sort((a, b) => b.uploadedAt.compareTo(a.uploadedAt));

  // Listen for changes
  await for (final _ in box.watch()) {
    yield box.values.where((d) => d.examId == examId).toList()
      ..sort((a, b) => b.uploadedAt.compareTo(a.uploadedAt));
  }
});

/// Provider for a single document by ID
final documentByIdProvider = Provider.family<Document?, String>((ref, docId) {
  final box = ref.watch(documentsBoxProvider);
  return box.get(docId);
});

/// Document repository for CRUD operations
class DocumentRepository {
  final Box<Document> _documentsBox;
  final PDFService _pdfService;
  final ExamRepository _examRepository;

  DocumentRepository(this._documentsBox, this._pdfService, this._examRepository);

  /// Upload and process a PDF file
  Future<Document> uploadPDF({
    required String examId,
    required String fileName,
    required String sourcePath,
  }) async {
    // Copy file to app directory
    final file = await _pdfService.pickPDFFile();
    if (file == null) {
      throw Exception('Dosya secilemedi');
    }

    final newPath = await _pdfService.copyToAppDirectory(file);
    final fileSize = await _pdfService.getFileSize(newPath);

    // Create document record
    final document = Document(
      id: _uuid.v4(),
      examId: examId,
      fileName: file.name,
      filePath: newPath,
      fileSize: fileSize,
      isProcessed: false,
    );

    await _documentsBox.put(document.id, document);

    // Add document to exam
    await _examRepository.addDocumentToExam(examId, document.id);

    return document;
  }

  /// Process document to extract text
  Future<Document> processDocument(String documentId) async {
    final document = _documentsBox.get(documentId);
    if (document == null) {
      throw Exception('Dokuman bulunamadi');
    }

    try {
      // Extract text from PDF
      final text = await _pdfService.extractText(document.filePath);
      final pageCount = await _pdfService.getPageCount(document.filePath);

      // Update document with extracted text
      final updatedDoc = document.copyWith(
        extractedText: text,
        pageCount: pageCount,
        isProcessed: true,
        processingError: null,
      );

      await _documentsBox.put(documentId, updatedDoc);
      return updatedDoc;
    } catch (e) {
      // Update document with error
      final updatedDoc = document.copyWith(
        isProcessed: true,
        processingError: e.toString(),
      );
      await _documentsBox.put(documentId, updatedDoc);
      return updatedDoc;
    }
  }

  /// Delete a document
  Future<void> deleteDocument(String documentId) async {
    final document = _documentsBox.get(documentId);
    if (document != null) {
      // Delete file
      await _pdfService.deleteFile(document.filePath);

      // Remove from exam
      await _examRepository.removeDocumentFromExam(document.examId, documentId);

      // Delete from database
      await _documentsBox.delete(documentId);
    }
  }

  /// Get document by ID
  Document? getDocument(String documentId) {
    return _documentsBox.get(documentId);
  }

  /// Update document summary
  Future<void> updateSummary(String documentId, String summary) async {
    final document = _documentsBox.get(documentId);
    if (document != null) {
      await _documentsBox.put(
        documentId,
        document.copyWith(aiSummary: summary),
      );
    }
  }
}

/// Provider for document repository
final documentRepositoryProvider = Provider<DocumentRepository>((ref) {
  final documentsBox = ref.watch(documentsBoxProvider);
  final pdfService = ref.watch(pdfServiceProvider);
  final examRepository = ref.watch(examRepositoryProvider);
  return DocumentRepository(documentsBox, pdfService, examRepository);
});
