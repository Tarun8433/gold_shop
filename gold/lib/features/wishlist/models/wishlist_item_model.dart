import '../../home/models/product_model.dart';

class WishlistItemModel {
  final String id;
  final String productId;
  final ProductModel? product;
  final DateTime addedAt;

  WishlistItemModel({
    required this.id,
    required this.productId,
    this.product,
    required this.addedAt,
  });

  factory WishlistItemModel.fromJson(Map<String, dynamic> json) {
    return WishlistItemModel(
      id: json['_id'] ?? json['id'] ?? '',
      productId: json['product'] is Map ? json['product']['_id'] : (json['product'] ?? json['productId'] ?? ''),
      product: json['product'] is Map ? ProductModel.fromJson(json['product']) : null,
      addedAt: json['addedAt'] != null
          ? DateTime.parse(json['addedAt'])
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'product': productId,
      'addedAt': addedAt.toIso8601String(),
    };
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'productId': productId,
      'addedAt': addedAt.toIso8601String(),
    };
  }
}
