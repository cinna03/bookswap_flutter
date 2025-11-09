enum BookCondition {
  newBook('New'),
  likeNew('Like New'),
  good('Good'),
  used('Used');

  const BookCondition(this.label);
  final String label;
}

class BookModel {
  final String id;
  final String title;
  final String author;
  final BookCondition condition;
  final String? coverImageUrl;
  final String ownerId;
  final String ownerEmail;
  final DateTime createdAt;
  final DateTime updatedAt;
  final SwapStatus swapStatus;

  BookModel({
    required this.id,
    required this.title,
    required this.author,
    required this.condition,
    this.coverImageUrl,
    required this.ownerId,
    required this.ownerEmail,
    required this.createdAt,
    required this.updatedAt,
    this.swapStatus = SwapStatus.available,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'author': author,
      'condition': condition.name,
      'coverImageUrl': coverImageUrl,
      'ownerId': ownerId,
      'ownerEmail': ownerEmail,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'swapStatus': swapStatus.name,
    };
  }

  factory BookModel.fromMap(Map<String, dynamic> map) {
    return BookModel(
      id: map['id'] ?? '',
      title: map['title'] ?? '',
      author: map['author'] ?? '',
      condition: BookCondition.values.firstWhere(
        (e) => e.name == map['condition'],
        orElse: () => BookCondition.used,
      ),
      coverImageUrl: map['coverImageUrl'],
      ownerId: map['ownerId'] ?? '',
      ownerEmail: map['ownerEmail'] ?? '',
      createdAt: DateTime.parse(map['createdAt'] ?? DateTime.now().toIso8601String()),
      updatedAt: DateTime.parse(map['updatedAt'] ?? DateTime.now().toIso8601String()),
      swapStatus: SwapStatus.values.firstWhere(
        (e) => e.name == map['swapStatus'],
        orElse: () => SwapStatus.available,
      ),
    );
  }

  BookModel copyWith({
    String? id,
    String? title,
    String? author,
    BookCondition? condition,
    String? coverImageUrl,
    String? ownerId,
    String? ownerEmail,
    DateTime? createdAt,
    DateTime? updatedAt,
    SwapStatus? swapStatus,
  }) {
    return BookModel(
      id: id ?? this.id,
      title: title ?? this.title,
      author: author ?? this.author,
      condition: condition ?? this.condition,
      coverImageUrl: coverImageUrl ?? this.coverImageUrl,
      ownerId: ownerId ?? this.ownerId,
      ownerEmail: ownerEmail ?? this.ownerEmail,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      swapStatus: swapStatus ?? this.swapStatus,
    );
  }
}

enum SwapStatus {
  available,
  pending,
  accepted,
  completed,
  cancelled,
}

