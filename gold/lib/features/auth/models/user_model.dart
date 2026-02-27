class PaymentSettings {
  final bool emiEnabled;
  final bool partialPaymentEnabled;
  final List<int> allowedEmiTenures;
  final int minPartialPaymentPercent;
  final int maxPartialPaymentPercent;
  final bool canConvertPartialToEmi;
  final double creditLimit;
  final int trustScore;

  const PaymentSettings({
    this.emiEnabled = false,
    this.partialPaymentEnabled = false,
    this.allowedEmiTenures = const [],
    this.minPartialPaymentPercent = 10,
    this.maxPartialPaymentPercent = 90,
    this.canConvertPartialToEmi = false,
    this.creditLimit = 0,
    this.trustScore = 0,
  });

  factory PaymentSettings.fromJson(Map<String, dynamic>? json) {
    if (json == null) return const PaymentSettings();
    return PaymentSettings(
      emiEnabled: json['emiEnabled'] == true,
      partialPaymentEnabled: json['partialPaymentEnabled'] == true,
      allowedEmiTenures: List<int>.from(json['allowedEmiTenures'] ?? []),
      minPartialPaymentPercent: (json['minPartialPaymentPercent'] as num?)?.toInt() ?? 10,
      maxPartialPaymentPercent: (json['maxPartialPaymentPercent'] as num?)?.toInt() ?? 90,
      canConvertPartialToEmi: json['canConvertPartialToEmi'] == true,
      creditLimit: (json['creditLimit'] as num?)?.toDouble() ?? 0,
      trustScore: (json['trustScore'] as num?)?.toInt() ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'emiEnabled': emiEnabled,
      'partialPaymentEnabled': partialPaymentEnabled,
      'allowedEmiTenures': allowedEmiTenures,
      'minPartialPaymentPercent': minPartialPaymentPercent,
      'maxPartialPaymentPercent': maxPartialPaymentPercent,
      'canConvertPartialToEmi': canConvertPartialToEmi,
      'creditLimit': creditLimit,
      'trustScore': trustScore,
    };
  }
}

class UserModel {
  final String id;
  final String name;
  final String? email;
  final String? phone;
  final String? avatar;
  final String? address;
  final PaymentSettings paymentSettings;

  UserModel({
    required this.id,
    required this.name,
    this.email,
    this.phone,
    this.avatar,
    this.address,
    this.paymentSettings = const PaymentSettings(),
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['_id'] ?? json['id'] ?? '',
      name: json['name'] ?? '',
      email: json['email'],
      phone: json['phone'],
      avatar: json['avatar'],
      address: json['address'],
      paymentSettings: PaymentSettings.fromJson(
        json['paymentSettings'] as Map<String, dynamic>?,
      ),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'phone': phone,
      'avatar': avatar,
      'address': address,
      'paymentSettings': paymentSettings.toJson(),
    };
  }

  // Helper method to get display contact (email or phone)
  String get displayContact => email ?? phone ?? 'No contact';

  // Payment settings helpers
  bool get canUseEmi => paymentSettings.emiEnabled;
  bool get canUsePartialPayment => paymentSettings.partialPaymentEnabled;
  List<int> get availableEmiTenures => paymentSettings.allowedEmiTenures;
}
