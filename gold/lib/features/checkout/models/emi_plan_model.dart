class EMIPlanModel {
  final String id;
  final int months;
  final double interestRate;
  final double monthlyInstallment;
  final double totalAmount;
  final double processingFee;

  EMIPlanModel({
    required this.id,
    required this.months,
    required this.interestRate,
    required this.monthlyInstallment,
    required this.totalAmount,
    required this.processingFee,
  });

  factory EMIPlanModel.fromJson(Map<String, dynamic> json) {
    return EMIPlanModel(
      id: json['_id'] ?? '',
      months: json['months'] ?? 0,
      interestRate: (json['interestRate'] ?? 0).toDouble(),
      monthlyInstallment: (json['monthlyInstallment'] ?? 0).toDouble(),
      totalAmount: (json['totalAmount'] ?? 0).toDouble(),
      processingFee: (json['processingFee'] ?? 0).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'months': months,
      'interestRate': interestRate,
      'monthlyInstallment': monthlyInstallment,
      'totalAmount': totalAmount,
      'processingFee': processingFee,
    };
  }
}
