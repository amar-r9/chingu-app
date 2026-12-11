enum MemoryStatus { pending, approved, unknown }

class Memory {
  Memory({
    required this.id,
    required this.text,
    required this.category,
    required this.status,
    this.source,
    this.createdAt,
    this.expiresAt,
  });

  final String id;
  final String text;
  final String category;
  final MemoryStatus status;
  final String? source;
  final DateTime? createdAt;
  final DateTime? expiresAt;

  bool get isPending => status == MemoryStatus.pending;

  Memory copyWith({String? text, MemoryStatus? status}) => Memory(
    id: id,
    text: text ?? this.text,
    category: category,
    status: status ?? this.status,
    source: source,
    createdAt: createdAt,
    expiresAt: expiresAt,
  );

  factory Memory.fromJson(Map<String, dynamic> j) => Memory(
    id: '${j['id']}',
    text: j['text'] as String? ?? '',
    category: j['category'] as String? ?? 'OTHER',
    source: j['source'] as String?,
    status: switch (j['status']) {
      'PENDING' => MemoryStatus.pending,
      'APPROVED' => MemoryStatus.approved,
      _ => MemoryStatus.unknown,
    },
    createdAt: DateTime.tryParse(j['createdAt'] as String? ?? ''),
    expiresAt: DateTime.tryParse(j['expiresAt'] as String? ?? ''),
  );
}

/// Backend categories for the onboarding interests (screen 02).
const interestCategories = {
  'Movies': 'MOVIES',
  'Books': 'BOOKS',
  'Food': 'FOOD',
  'Music': 'MUSIC',
  'Walks': 'OUTDOORS',
  'Gardening': 'HOBBIES',
};
