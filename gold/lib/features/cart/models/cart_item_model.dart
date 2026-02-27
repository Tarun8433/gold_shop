import '../../home/models/product_model.dart';

class CartItemModel {
  final String id;
  final String productId;
  final ProductModel? product;
  final int quantity;
  final String? size;
  final DateTime addedAt;

  CartItemModel({
    required this.id,
    required this.productId,
    this.product,
    required this.quantity,
    this.size,
    required this.addedAt,
  });

  factory CartItemModel.fromJson(Map<String, dynamic> json) {
    return CartItemModel(
      id: json['_id'] ?? json['id'] ?? '',
      productId: json['product'] is Map ? json['product']['_id'] : (json['product'] ?? json['productId'] ?? ''),
      product: json['product'] is Map ? ProductModel.fromJson(json['product']) : null,
      quantity: json['quantity'] ?? 1,
      size: json['size'],
      addedAt: json['addedAt'] != null
          ? DateTime.parse(json['addedAt'])
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'product': productId,
      'quantity': quantity,
      'size': size,
      'addedAt': addedAt.toIso8601String(),
    };
  }

  // For Local DB
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'productId': productId,
      'quantity': quantity,
      'size': size,
      'addedAt': addedAt.toIso8601String(),
    };
  }

  CartItemModel copyWith({
    String? id,
    String? productId,
    ProductModel? product,
    int? quantity,
    String? size,
    DateTime? addedAt,
  }) {
    return CartItemModel(
      id: id ?? this.id,
      productId: productId ?? this.productId,
      product: product ?? this.product,
      quantity: quantity ?? this.quantity,
      size: size ?? this.size,
      addedAt: addedAt ?? this.addedAt,
    );
  }
}
