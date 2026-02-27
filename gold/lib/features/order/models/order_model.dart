class OrderItemModel {
  final String productId;
  final int quantity;
  final double price;
  final double? makingCharges;
  final String? size;
  final String? image;

  OrderItemModel({
    required this.productId,
    required this.quantity,
    required this.price,
    this.makingCharges,
    this.size,
    this.image,
  });

  factory OrderItemModel.fromJson(Map<String, dynamic> json) {
    double? making;
    if (json['product'] is Map &&
        (json['product']['makingCharges'] != null)) {
      final raw = json['product']['makingCharges'];
      if (raw is num) {
        making = raw.toDouble();
      }
    }

    return OrderItemModel(
      productId: json['product'] is Map ? json['product']['_id'] : (json['product'] ?? ''),
      quantity: json['quantity'] ?? 0,
      price: (json['price'] ?? 0).toDouble(),
      makingCharges: making,
      size: json['size'],
      image: json['image'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'product': productId,
      'quantity': quantity,
      'price': price,
      // makingCharges is derived from product on backend, not sent from client
      'size': size,
      'image': image,
    };
  }
}

class OrderModel {
  final String id;
  final String orderId;
  final String userId;
  final DateTime createdAt;
  final DateTime? updatedAt;
  final String status;
  final Map<String, dynamic>? shippingAddress;
  final String? paymentMethod;
  final String paymentStatus;
  final OrderPayment payment;
  final OrderTracking? tracking;
  final double totalAmount;
  final List<OrderItemModel> items;

  OrderModel({
    required this.id,
    required this.orderId,
    required this.userId,
    required this.createdAt,
    this.updatedAt,
    required this.status,
    this.shippingAddress,
    this.paymentMethod,
    required this.paymentStatus,
    required this.payment,
    this.tracking,
    required this.totalAmount,
    required this.items,
  });

  factory OrderModel.fromJson(Map<String, dynamic> json) {
    final shipping = json['shippingAddress'];
    final trackingJson = json['tracking'] as Map<String, dynamic>?;
    return OrderModel(
      id: json['_id'] ?? '',
      orderId: json['orderId'] ?? '',
      userId: json['user'] is Map
          ? (json['user']['_id'] ?? '')
          : (json['user'] ?? ''),
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'])
          : DateTime.now(),
      updatedAt: json['updatedAt'] != null
          ? DateTime.parse(json['updatedAt'])
          : null,
      status: json['status'] ?? 'pending',
      shippingAddress: shipping is Map<String, dynamic>
          ? shipping
          : shipping is Map
              ? Map<String, dynamic>.from(shipping)
              : null,
      paymentMethod: json['paymentMethod'],
      paymentStatus: json['paymentStatus'] ?? 'pending',
      payment: OrderPayment.fromJson(
        json['payment'] as Map<String, dynamic>? ?? const {},
      ),
      tracking: trackingJson != null
          ? OrderTracking.fromJson(trackingJson)
          : null,
      totalAmount: (json['totalAmount'] ?? 0).toDouble(),
      items: (json['items'] as List<dynamic>? ?? [])
          .map((e) => OrderItemModel.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}

class OrderPaymentEmiPlan {
  final String? planId;
  final int? months;
  final double? interestRate;
  final double? monthlyInstallment;
  final double? totalAmount;
  final int installmentsPaid;

  const OrderPaymentEmiPlan({
    this.planId,
    this.months,
    this.interestRate,
    this.monthlyInstallment,
    this.totalAmount,
    this.installmentsPaid = 0,
  });

  factory OrderPaymentEmiPlan.fromJson(Map<String, dynamic> json) {
    return OrderPaymentEmiPlan(
      planId: json['planId']?.toString(),
      months: json['months'] as int?,
      interestRate: (json['interestRate'] as num?)?.toDouble(),
      monthlyInstallment:
          (json['monthlyInstallment'] as num?)?.toDouble(),
      totalAmount: (json['totalAmount'] as num?)?.toDouble(),
      installmentsPaid: json['installmentsPaid'] is int
          ? json['installmentsPaid'] as int
          : (json['installmentsPaid'] ?? 0),
    );
  }
}

class OrderPayment {
  final String method;
  final String type;
  final String status;
  final double amountPaid;
  final double amountToPay;
  final double? partialAmount;
  final double? remainingAmount;
  final OrderPaymentEmiPlan? emiPlan;

  const OrderPayment({
    required this.method,
    required this.type,
    required this.status,
    required this.amountPaid,
    required this.amountToPay,
    this.partialAmount,
    this.remainingAmount,
    this.emiPlan,
  });

  factory OrderPayment.fromJson(Map<String, dynamic> json) {
    final emiJson = json['emiPlan'] as Map<String, dynamic>?;
    return OrderPayment(
      method: json['method'] ?? 'cash',
      type: json['type'] ?? 'full',
      status: json['status'] ?? 'pending',
      amountPaid: (json['amountPaid'] ?? 0).toDouble(),
      amountToPay: (json['amountToPay'] ?? 0).toDouble(),
      partialAmount: json['partialAmount'] != null
          ? (json['partialAmount'] as num).toDouble()
          : null,
      remainingAmount: json['remainingAmount'] != null
          ? (json['remainingAmount'] as num).toDouble()
          : null,
      emiPlan:
          emiJson != null ? OrderPaymentEmiPlan.fromJson(emiJson) : null,
    );
  }
}

class OrderTrackingHistoryEntry {
  final String? status;
  final String? location;
  final DateTime? date;

  const OrderTrackingHistoryEntry({
    this.status,
    this.location,
    this.date,
  });

  factory OrderTrackingHistoryEntry.fromJson(Map<String, dynamic> json) {
    return OrderTrackingHistoryEntry(
      status: json['status']?.toString(),
      location: json['location']?.toString(),
      date:
          json['date'] != null ? DateTime.parse(json['date'].toString()) : null,
    );
  }
}

class OrderTracking {
  final String? carrier;
  final String? trackingNumber;
  final List<OrderTrackingHistoryEntry> history;

  const OrderTracking({
    this.carrier,
    this.trackingNumber,
    required this.history,
  });

  factory OrderTracking.fromJson(Map<String, dynamic> json) {
    final historyJson = json['history'] as List<dynamic>? ?? const [];
    return OrderTracking(
      carrier: json['carrier']?.toString(),
      trackingNumber: json['trackingNumber']?.toString(),
      history: historyJson
          .map(
            (e) => OrderTrackingHistoryEntry.fromJson(
              e as Map<String, dynamic>,
            ),
          )
          .toList(),
    );
  }
}
