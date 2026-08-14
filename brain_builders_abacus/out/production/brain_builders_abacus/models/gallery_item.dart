class GalleryItemModel {
  final int id;
  final String imageUrl;
  final String caption;

  GalleryItemModel({
    required this.id,
    required this.imageUrl,
    required this.caption,
  });

  factory GalleryItemModel.fromJson(Map<String, dynamic> json) {
    return GalleryItemModel(
      id: json['id'],
      imageUrl: json['image_url'] ?? '',
      caption: json['caption'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'image_url': imageUrl,
      'caption': caption,
    };
  }
}
