class AnnouncementModel {
  final int id;
  final String title;
  final String content;
  final String dateStr;

  AnnouncementModel({
    required this.id,
    required this.title,
    required this.content,
    required this.dateStr,
  });

  factory AnnouncementModel.fromJson(Map<String, dynamic> json) {
    return AnnouncementModel(
      id: json['id'],
      title: json['title'] ?? '',
      content: json['content'] ?? '',
      dateStr: json['date_str'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'content': content,
      'date_str': dateStr,
    };
  }
}
