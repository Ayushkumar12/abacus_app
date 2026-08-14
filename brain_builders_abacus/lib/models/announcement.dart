class AnnouncementModel {
  final int id;
  final String title;
  final String content;
  final String dateStr;
  final String? apkUrl;
  final String? versionName;

  AnnouncementModel({
    required this.id,
    required this.title,
    required this.content,
    required this.dateStr,
    this.apkUrl,
    this.versionName,
  });

  bool get isAppUpdate => apkUrl != null && apkUrl!.trim().isNotEmpty;

  factory AnnouncementModel.fromJson(Map<String, dynamic> json) {
    return AnnouncementModel(
      id: json['id'],
      title: json['title'] ?? '',
      content: json['content'] ?? '',
      dateStr: json['date_str'] ?? '',
      apkUrl: json['apk_url'],
      versionName: json['version_name'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'content': content,
      'date_str': dateStr,
      'apk_url': apkUrl,
      'version_name': versionName,
    };
  }
}
