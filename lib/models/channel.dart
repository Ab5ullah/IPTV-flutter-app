class Channel {
  final String id;
  final String name;
  final String? network;
  final String? country;
  final List<String> languages;
  final List<String> categories;
  final String? logo;
  final bool isNsfw;
  final String? launched;
  final String? closed;
  final String? replacedBy;
  final String? website;
  final bool isClosed;

  Channel({
    required this.id,
    required this.name,
    this.network,
    this.country,
    this.languages = const [],
    this.categories = const [],
    this.logo,
    this.isNsfw = false,
    this.launched,
    this.closed,
    this.replacedBy,
    this.website,
    bool? isClosed,
  }) : isClosed = isClosed ?? (closed != null && closed.isNotEmpty);

  factory Channel.fromJson(Map<String, dynamic> json) {
    return Channel(
      id: json['id'] ?? '',
      name: json['name'] ?? 'Unknown Channel',
      network: json['network'],
      country: json['country'],
      languages: json['languages'] != null
          ? List<String>.from(json['languages'])
          : [],
      categories: json['categories'] != null
          ? List<String>.from(json['categories'])
          : [],
      logo: json['logo'],
      isNsfw: json['is_nsfw'] ?? false,
      launched: json['launched'],
      closed: json['closed'],
      replacedBy: json['replaced_by'],
      website: json['website'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'network': network,
      'country': country,
      'languages': languages,
      'categories': categories,
      'logo': logo,
      'is_nsfw': isNsfw,
      'launched': launched,
      'closed': closed,
      'replaced_by': replacedBy,
      'website': website,
    };
  }

  bool get isActive => !isClosed;
}
