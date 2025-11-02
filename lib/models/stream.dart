class StreamModel {
  final String channel;
  final String url;
  final String? httpReferrer;
  final String? userAgent;
  final int? width;
  final int? height;

  StreamModel({
    required this.channel,
    required this.url,
    this.httpReferrer,
    this.userAgent,
    this.width,
    this.height,
  });

  factory StreamModel.fromJson(Map<String, dynamic> json) {
    return StreamModel(
      channel: json['channel'] ?? '',
      url: json['url'] ?? '',
      httpReferrer: json['http_referrer'],
      userAgent: json['user_agent'],
      width: json['width'],
      height: json['height'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'channel': channel,
      'url': url,
      'http_referrer': httpReferrer,
      'user_agent': userAgent,
      'width': width,
      'height': height,
    };
  }

  String get quality {
    if (height != null) {
      return '${height}p';
    }
    return 'Auto';
  }
}
