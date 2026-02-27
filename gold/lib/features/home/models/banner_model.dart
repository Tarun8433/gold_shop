class BannerModel {
  final String id;
  final String image;
  final String? title;
  final String? subtitle;
  final String? linkUrl;

  BannerModel({
    required this.id,
    required this.image,
    this.title,
    this.subtitle,
    this.linkUrl,
  });

  factory BannerModel.fromJson(Map<String, dynamic> json) {
    return BannerModel(
      id: json['_id']?.toString() ?? '',
      image: json['image'] as String,
      title: json['title'] as String?,
      subtitle: json['subtitle'] as String?,
      linkUrl: json['linkUrl'] as String?,
    );
  }
}

