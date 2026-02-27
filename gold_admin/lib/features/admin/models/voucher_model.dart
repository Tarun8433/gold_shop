class VoucherModel {
  final String id;
  final String code;
  final String type; // 'percentage' or 'fixed'
  final double value;
  final double? minPurchase;
  final double? maxDiscount;
  final String? description;
  final DateTime startDate;
  final DateTime endDate;
  final int? usageLimit;
  final int usedCount;
  final bool isActive;
  final DateTime createdAt;
  final DateTime updatedAt;

  VoucherModel({
    required this.id,
    required this.code,
    required this.type,
    required this.value,
    this.minPurchase,
    this.maxDiscount,
    this.description,
    required this.startDate,
    required this.endDate,
    this.usageLimit,
    this.usedCount = 0,
    this.isActive = true,
    required this.createdAt,
    required this.updatedAt,
  });

  factory VoucherModel.fromJson(Map<String, dynamic> json) {
    return VoucherModel(
      id: json['_id'] ?? json['id'] ?? '',
      code: json['code'] ?? '',
      type: json['discountType'] ?? json['type'] ?? 'percentage',
      value: ((json['discountValue'] ?? json['value'] ?? 0) as num).toDouble(),
      minPurchase: json['minAmount'] != null
          ? (json['minAmount'] as num).toDouble()
          : json['minPurchase'] != null
              ? (json['minPurchase'] as num).toDouble()
              : null,
      maxDiscount: json['maxDiscount'] != null
          ? (json['maxDiscount'] as num).toDouble()
          : null,
      description: json['description'],
      startDate: json['startDate'] != null
          ? DateTime.parse(json['startDate'])
          : DateTime.now(),
      endDate: json['endDate'] != null
          ? DateTime.parse(json['endDate'])
          : DateTime.now().add(const Duration(days: 30)),
      usageLimit: json['usageLimit'],
      usedCount: json['usedCount'] ?? 0,
      isActive: json['isActive'] ?? true,
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'])
          : DateTime.now(),
      updatedAt: json['updatedAt'] != null
          ? DateTime.parse(json['updatedAt'])
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'code': code,
      'discountType': type,
      'discountValue': value,
      'minAmount': minPurchase,
      'maxDiscount': maxDiscount,
      'description': description,
      'startDate': startDate.toIso8601String(),
      'endDate': endDate.toIso8601String(),
      'usageLimit': usageLimit,
      'isActive': isActive,
    };
  }

  bool get isExpired => DateTime.now().isAfter(endDate);
  bool get isNotStarted => DateTime.now().isBefore(startDate);
  bool get isValid => isActive && !isExpired && !isNotStarted;

  String get formattedValue {
    if (type == 'percentage') {
      return '${value.toStringAsFixed(0)}%';
    } else {
      return '₹${value.toStringAsFixed(2)}';
    }
  }

  String get statusText {
    if (!isActive) return 'Inactive';
    if (isExpired) return 'Expired';
    if (isNotStarted) return 'Scheduled';
    return 'Active';
  }

  VoucherModel copyWith({
    String? id,
    String? code,
    String? type,
    double? value,
    double? minPurchase,
    double? maxDiscount,
    String? description,
    DateTime? startDate,
    DateTime? endDate,
    int? usageLimit,
    int? usedCount,
    bool? isActive,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return VoucherModel(
      id: id ?? this.id,
      code: code ?? this.code,
      type: type ?? this.type,
      value: value ?? this.value,
      minPurchase: minPurchase ?? this.minPurchase,
      maxDiscount: maxDiscount ?? this.maxDiscount,
      description: description ?? this.description,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      usageLimit: usageLimit ?? this.usageLimit,
      usedCount: usedCount ?? this.usedCount,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
