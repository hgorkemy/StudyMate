import 'package:hive/hive.dart';

part 'document.g.dart';

/// Represents a PDF document uploaded for an exam
@HiveType(typeId: 2)
class Document extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String examId;

  @HiveField(2)
  final String fileName;

  @HiveField(3)
  final String filePath;

  @HiveField(4)
  String? extractedText;

  @HiveField(5)
  String? aiSummary;

  @HiveField(6)
  List<String>? keywords;

  @HiveField(7)
  final DateTime uploadedAt;

  @HiveField(8)
  bool isProcessed;

  @HiveField(9)
  int? pageCount;

  @HiveField(10)
  int? fileSize;

  @HiveField(11)
  String? processingError;

  Document({
    required this.id,
    required this.examId,
    required this.fileName,
    required this.filePath,
    this.extractedText,
    this.aiSummary,
    this.keywords,
    DateTime? uploadedAt,
    this.isProcessed = false,
    this.pageCount,
    this.fileSize,
    this.processingError,
  }) : uploadedAt = uploadedAt ?? DateTime.now();

  /// Check if document has extracted text
  bool get hasText => extractedText != null && extractedText!.isNotEmpty;

  /// Check if document has AI summary
  bool get hasSummary => aiSummary != null && aiSummary!.isNotEmpty;

  /// Check if processing failed
  bool get hasError => processingError != null && processingError!.isNotEmpty;

  /// Word count of extracted text
  int get wordCount {
    if (!hasText) return 0;
    return extractedText!.split(RegExp(r'\s+')).length;
  }

  /// File size formatted (KB, MB)
  String get formattedSize {
    if (fileSize == null) return 'Bilinmiyor';
    if (fileSize! < 1024) return '$fileSize B';
    if (fileSize! < 1024 * 1024) return '${(fileSize! / 1024).toStringAsFixed(1)} KB';
    return '${(fileSize! / (1024 * 1024)).toStringAsFixed(1)} MB';
  }

  /// Create a copy with updated fields
  Document copyWith({
    String? id,
    String? examId,
    String? fileName,
    String? filePath,
    String? extractedText,
    String? aiSummary,
    List<String>? keywords,
    DateTime? uploadedAt,
    bool? isProcessed,
    int? pageCount,
    int? fileSize,
    String? processingError,
  }) {
    return Document(
      id: id ?? this.id,
      examId: examId ?? this.examId,
      fileName: fileName ?? this.fileName,
      filePath: filePath ?? this.filePath,
      extractedText: extractedText ?? this.extractedText,
      aiSummary: aiSummary ?? this.aiSummary,
      keywords: keywords ?? (this.keywords != null ? List.from(this.keywords!) : null),
      uploadedAt: uploadedAt ?? this.uploadedAt,
      isProcessed: isProcessed ?? this.isProcessed,
      pageCount: pageCount ?? this.pageCount,
      fileSize: fileSize ?? this.fileSize,
      processingError: processingError ?? this.processingError,
    );
  }

  @override
  String toString() {
    return 'Document(id: $id, fileName: $fileName, processed: $isProcessed)';
  }
}
