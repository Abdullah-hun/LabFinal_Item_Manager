class Item {
  const Item({
    required this.id,
    required this.title,
    required this.description,
    required this.price,
    this.thumbnail = '',
  });

  final int id;
  final String title;
  final String description;
  final double price;
  final String thumbnail;

  factory Item.fromJson(Map<String, dynamic> json) {
    return Item(
      id: (json['id'] as num?)?.toInt() ?? 0,
      title: json['title']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      price: (json['price'] as num?)?.toDouble() ?? 0.0,
      thumbnail: json['thumbnail']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
        'title': title,
        'description': description,
        'price': price,
      };

  Item copyWith({
    int? id,
    String? title,
    String? description,
    double? price,
    String? thumbnail,
  }) {
    return Item(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      price: price ?? this.price,
      thumbnail: thumbnail ?? this.thumbnail,
    );
  }
}
