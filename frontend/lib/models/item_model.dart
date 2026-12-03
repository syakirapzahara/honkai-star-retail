class Item {
  final int id;
  final String name;

  final String type;
  final String label;

  final String desc;
  int stock;
  final int price;

  final String emoji;
  final String? imagePath;

  final String rarity;
  final String category;

  final String? eventTag;

  Item({
    required this.id,
    required this.name,
    required this.type,
    required this.label,
    required this.desc,
    required this.stock,
    required this.price,
    required this.emoji,
    this.imagePath,
    required this.rarity,
    required this.category,
    this.eventTag,
  });

  // Build an Item from an API row. The backend sends `description` and
  // `imagePath`/`eventTag` (camelCase aliases set in the SQL SELECT).
  factory Item.fromJson(Map<String, dynamic> json) {
    return Item(
      id: json['id'] as int,
      name: json['name'] as String,
      type: json['type'] as String? ?? 'resource',
      label: json['label'] as String? ?? '',
      desc: (json['description'] ?? json['desc'] ?? '') as String,
      stock: json['stock'] as int? ?? 0,
      price: json['price'] as int? ?? 0,
      emoji: json['emoji'] as String? ?? '',
      imagePath: json['imagePath'] as String?,
      rarity: json['rarity'] as String? ?? '3-star',
      category: json['category'] as String? ?? 'RESOURCE',
      eventTag: json['eventTag'] as String?,
    );
  }

  // Shape the admin create/update body the backend expects.
  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'type': type,
      'label': label,
      'description': desc,
      'stock': stock,
      'price': price,
      'emoji': emoji,
      'imagePath': imagePath,
      'rarity': rarity,
      'category': category,
      'eventTag': eventTag,
    };
  }
}
