class ProductModel {
  final String id;
  final String name;
  final String description;
  final double price;
  final double? originalPrice;
  final double makingCharges;
  final double? makingChargesPercent;
  final List<String> images;
  final String category;
  final String? material;
  final double? weight;
  final List<String>? sizes;
  final String? variantType;
  final int stock;
  final double rating;
  final int numReviews;
  final bool isFeatured;
  final bool isNewArrival;
  final bool isBestSeller;
  final List<String>? tags;
  final int soldCount;
  final int viewCount;
  final DateTime createdAt;
  final DateTime updatedAt;

  ProductModel({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    this.originalPrice,
    this.makingCharges = 0.0,
    this.makingChargesPercent,
    required this.images,
    required this.category,
    this.material,
    this.weight,
    this.sizes,
    this.variantType,
    required this.stock,
    this.rating = 0.0,
    this.numReviews = 0,
    this.isFeatured = false,
    this.isNewArrival = false,
    this.isBestSeller = false,
    this.tags,
    this.soldCount = 0,
    this.viewCount = 0,
    required this.createdAt,
    required this.updatedAt,
  });

  // From JSON (API response)
  factory ProductModel.fromJson(Map<String, dynamic> json) {
    return ProductModel(
      id: json['_id'] ?? json['id'] ?? '',
      name: json['name'] ?? '',
      description: json['description'] ?? '',
      price: (json['price'] ?? 0).toDouble(),
      originalPrice: json['originalPrice'] != null
          ? (json['originalPrice']).toDouble()
          : null,
      makingCharges: (json['makingCharges'] ?? 0).toDouble(),
      makingChargesPercent: json['makingChargesPercent'] != null
          ? (json['makingChargesPercent']).toDouble()
          : null,
      images: json['images'] != null
          ? List<String>.from(json['images'])
          : [],
      category: json['category'] ?? '',
      material: json['material'],
      weight: json['weight'] != null ? (json['weight']).toDouble() : null,
      sizes: json['sizes'] != null
          ? List<String>.from(json['sizes'])
          : null,
      variantType: json['variantType'],
      stock: json['stock'] ?? 0,
      rating: (json['rating'] ?? 0).toDouble(),
      numReviews: json['numReviews'] ?? 0,
      isFeatured: json['isFeatured'] ?? false,
      isNewArrival: json['isNewArrival'] ?? false,
      isBestSeller: json['isBestSeller'] ?? false,
      tags: json['tags'] != null
          ? List<String>.from(json['tags'])
          : null,
      soldCount: json['soldCount'] ?? 0,
      viewCount: json['viewCount'] ?? 0,
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'])
          : DateTime.now(),
      updatedAt: json['updatedAt'] != null
          ? DateTime.parse(json['updatedAt'])
          : DateTime.now(),
    );
  }

  // To JSON (for API)
  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'name': name,
      'description': description,
      'price': price,
      'originalPrice': originalPrice,
       'makingCharges': makingCharges,
       'makingChargesPercent': makingChargesPercent,
      'images': images,
      'category': category,
      'material': material,
      'weight': weight,
      'sizes': sizes,
      'variantType': variantType,
      'stock': stock,
      'rating': rating,
      'numReviews': numReviews,
      'isFeatured': isFeatured,
      'isNewArrival': isNewArrival,
      'isBestSeller': isBestSeller,
      'tags': tags,
      'soldCount': soldCount,
      'viewCount': viewCount,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  // To Map (for SQLite)
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'price': price,
      'originalPrice': originalPrice,
      'makingCharges': makingCharges,
      'makingChargesPercent': makingChargesPercent,
      'images': images.join(','), // Store as comma-separated string
      'category': category,
      'material': material,
      'weight': weight,
      'sizes': sizes?.join(','), // Store as comma-separated string
      'variantType': variantType,
      'stock': stock,
      'rating': rating,
      'numReviews': numReviews,
      'isFeatured': isFeatured ? 1 : 0,
      'isNewArrival': isNewArrival ? 1 : 0,
      'isBestSeller': isBestSeller ? 1 : 0,
      'tags': tags?.join(','), // Store as comma-separated string
      'soldCount': soldCount,
      'viewCount': viewCount,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  // From Map (from SQLite)
  factory ProductModel.fromMap(Map<String, dynamic> map) {
    return ProductModel(
      id: map['id'] ?? '',
      name: map['name'] ?? '',
      description: map['description'] ?? '',
      price: (map['price'] ?? 0).toDouble(),
      originalPrice: map['originalPrice'] != null
          ? (map['originalPrice']).toDouble()
          : null,
      makingCharges: (map['makingCharges'] ?? 0).toDouble(),
      makingChargesPercent: map['makingChargesPercent'] != null
          ? (map['makingChargesPercent']).toDouble()
          : null,
      images: map['images'] != null && map['images'].toString().isNotEmpty
          ? map['images'].toString().split(',')
          : [],
      category: map['category'] ?? '',
      material: map['material'],
      weight: map['weight'] != null ? (map['weight']).toDouble() : null,
      sizes: map['sizes'] != null && map['sizes'].toString().isNotEmpty
          ? map['sizes'].toString().split(',')
          : null,
      variantType: map['variantType'],
      stock: map['stock'] ?? 0,
      rating: (map['rating'] ?? 0).toDouble(),
      numReviews: map['numReviews'] ?? 0,
      isFeatured: (map['isFeatured'] ?? 0) == 1,
      isNewArrival: (map['isNewArrival'] ?? 0) == 1,
      isBestSeller: (map['isBestSeller'] ?? 0) == 1,
      tags: map['tags'] != null && map['tags'].toString().isNotEmpty
          ? map['tags'].toString().split(',')
          : null,
      soldCount: map['soldCount'] ?? 0,
      viewCount: map['viewCount'] ?? 0,
      createdAt: map['createdAt'] != null
          ? DateTime.parse(map['createdAt'])
          : DateTime.now(),
      updatedAt: map['updatedAt'] != null
          ? DateTime.parse(map['updatedAt'])
          : DateTime.now(),
    );
  }

  // Helper getters
  bool get hasDiscount => originalPrice != null && originalPrice! > price;

  double get discountPercentage {
    if (!hasDiscount) return 0;
    return ((originalPrice! - price) / originalPrice!) * 100;
  }

  bool get isInStock => stock > 0;

  String get formattedPrice => '₹${price.toStringAsFixed(2)}';

  String get formattedOriginalPrice =>
      originalPrice != null ? '₹${originalPrice!.toStringAsFixed(2)}' : '';

  String get mainImage => images.isNotEmpty ? images.first : '';

  // Copy with
  ProductModel copyWith({
    String? id,
    String? name,
    String? description,
    double? price,
    double? originalPrice,
    double? makingCharges,
    double? makingChargesPercent,
    List<String>? images,
    String? category,
    String? material,
    double? weight,
    List<String>? sizes,
    String? variantType,
    int? stock,
    double? rating,
    int? numReviews,
    bool? isFeatured,
    bool? isNewArrival,
    bool? isBestSeller,
    List<String>? tags,
    int? soldCount,
    int? viewCount,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return ProductModel(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      price: price ?? this.price,
      originalPrice: originalPrice ?? this.originalPrice,
      makingCharges: makingCharges ?? this.makingCharges,
      makingChargesPercent: makingChargesPercent ?? this.makingChargesPercent,
      images: images ?? this.images,
      category: category ?? this.category,
      material: material ?? this.material,
      weight: weight ?? this.weight,
      sizes: sizes ?? this.sizes,
      variantType: variantType ?? this.variantType,
      stock: stock ?? this.stock,
      rating: rating ?? this.rating,
      numReviews: numReviews ?? this.numReviews,
      isFeatured: isFeatured ?? this.isFeatured,
      isNewArrival: isNewArrival ?? this.isNewArrival,
      isBestSeller: isBestSeller ?? this.isBestSeller,
      tags: tags ?? this.tags,
      soldCount: soldCount ?? this.soldCount,
      viewCount: viewCount ?? this.viewCount,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
