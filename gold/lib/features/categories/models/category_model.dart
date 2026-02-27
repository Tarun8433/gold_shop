class CategoryModel {
  final String id;
  final String name;
  final String? description;
  final String? image;
  final double? makingChargesMin;
  final double? makingChargesMax;
  final double? makingChargesPercentDefault;
  final Map<String, double>? makingChargesPercentByMaterial;
  final DateTime createdAt;
  final DateTime updatedAt;

  CategoryModel({
    required this.id,
    required this.name,
    this.description,
    this.image,
    this.makingChargesMin,
    this.makingChargesMax,
    this.makingChargesPercentDefault,
    this.makingChargesPercentByMaterial,
    required this.createdAt,
    required this.updatedAt,
  });

  factory CategoryModel.fromJson(Map<String, dynamic> json) {
    final rawPercentByMaterial = json['makingChargesPercentByMaterial'];

    final Map<String, double>? parsedPercentByMaterial =
        rawPercentByMaterial == null
            ? null
            : rawPercentByMaterial is Map
                ? Map<String, double>.from(
                    rawPercentByMaterial.map(
                      (k, v) => MapEntry(k.toString(), (v as num).toDouble()),
                    ),
                  )
                : rawPercentByMaterial is String &&
                        rawPercentByMaterial.isNotEmpty
                    ? () {
                        final entries = rawPercentByMaterial.split(',');
                        final result = <String, double>{};
                        for (final entry in entries) {
                          final parts = entry.split(':');
                          if (parts.length == 2) {
                            final key = parts[0];
                            final value = double.tryParse(parts[1]);
                            if (value != null) {
                              result[key] = value;
                            }
                          }
                        }
                        return result.isEmpty ? null : result;
                      }()
                    : null;

    return CategoryModel(
      id: json['_id'] ?? json['id'] ?? '',
      name: json['name'] ?? '',
      description: json['description'],
      image: json['image'],
      makingChargesMin: json['makingChargesMin'] != null
          ? (json['makingChargesMin'] as num).toDouble()
          : null,
      makingChargesMax: json['makingChargesMax'] != null
          ? (json['makingChargesMax'] as num).toDouble()
          : null,
      makingChargesPercentDefault: json['makingChargesPercentDefault'] != null
          ? (json['makingChargesPercentDefault'] as num).toDouble()
          : null,
      makingChargesPercentByMaterial: parsedPercentByMaterial,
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
      '_id': id,
      'name': name,
      'description': description,
      'image': image,
      'makingChargesMin': makingChargesMin,
      'makingChargesMax': makingChargesMax,
      'makingChargesPercentDefault': makingChargesPercentDefault,
      'makingChargesPercentByMaterial': makingChargesPercentByMaterial,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'image': image,
      'makingChargesMin': makingChargesMin,
      'makingChargesMax': makingChargesMax,
      'makingChargesPercentDefault': makingChargesPercentDefault,
      'makingChargesPercentByMaterial': makingChargesPercentByMaterial != null
          ? makingChargesPercentByMaterial!.entries
              .map((e) => '${e.key}:${e.value}')
              .join(',')
          : null,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }
}
