class PostModel {
  final String id;
  final String title;
  final String subtitle;
  final int iconCode;
  final String fontFamily;
  final int colorValue;
  final String authorId;
  final String authorEmail;
  final String? imageUrl;
  final DateTime createdAt;

  PostModel({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.iconCode,
    required this.fontFamily,
    required this.colorValue,
    required this.authorId,
    required this.authorEmail,
    this.imageUrl,
    required this.createdAt,
  });

  factory PostModel.fromJson(Map<String, dynamic> json) {
    return PostModel(
      id: json['id'],
      title: json['title'] ?? '',
      subtitle: json['subtitle'] ?? '',
      iconCode: (json['icon_code'] as num?)?.toInt() ?? 0xe3af,
      fontFamily: json['font_family'] ?? 'MaterialIcons',
      colorValue: (json['color_value'] as num?)?.toInt() ?? 0xFF448AFF,
      authorId: json['author_id'] ?? '',
      authorEmail: json['author_email'] ?? '',
      imageUrl: json['image_url'],
      createdAt: json['created_at'] != null 
          ? DateTime.parse(json['created_at']).toLocal()
          : DateTime.now(),
    );
  }
}
