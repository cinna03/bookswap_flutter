import 'book_model.dart';

class SwapModel {
  final String id;
  final String bookId;
  final String requesterId;
  final String requesterEmail;
  final String ownerId;
  final String ownerEmail;
  final SwapStatus status;
  final DateTime createdAt;
  final DateTime updatedAt;

  SwapModel({
    required this.id,
    required this.bookId,
    required this.requesterId,
    required this.requesterEmail,
    required this.ownerId,
    required this.ownerEmail,
    this.status = SwapStatus.pending,
    required this.createdAt,
    required this.updatedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'bookId': bookId,
      'requesterId': requesterId,
      'requesterEmail': requesterEmail,
      'ownerId': ownerId,
      'ownerEmail': ownerEmail,
      'status': status.name,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  factory SwapModel.fromMap(Map<String, dynamic> map) {
    return SwapModel(
      id: map['id'] ?? '',
      bookId: map['bookId'] ?? '',
      requesterId: map['requesterId'] ?? '',
      requesterEmail: map['requesterEmail'] ?? '',
      ownerId: map['ownerId'] ?? '',
      ownerEmail: map['ownerEmail'] ?? '',
      status: SwapStatus.values.firstWhere(
        (e) => e.name == map['status'],
        orElse: () => SwapStatus.pending,
      ),
      createdAt: DateTime.parse(map['createdAt'] ?? DateTime.now().toIso8601String()),
      updatedAt: DateTime.parse(map['updatedAt'] ?? DateTime.now().toIso8601String()),
    );
  }

  SwapModel copyWith({
    String? id,
    String? bookId,
    String? requesterId,
    String? requesterEmail,
    String? ownerId,
    String? ownerEmail,
    SwapStatus? status,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return SwapModel(
      id: id ?? this.id,
      bookId: bookId ?? this.bookId,
      requesterId: requesterId ?? this.requesterId,
      requesterEmail: requesterEmail ?? this.requesterEmail,
      ownerId: ownerId ?? this.ownerId,
      ownerEmail: ownerEmail ?? this.ownerEmail,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

