class Country {
  final String code;
  final String name;
  final String? flag;

  Country({required this.code, required this.name, this.flag});

  factory Country.fromJson(Map<String, dynamic> json) {
    return Country(
      code: json['code'] ?? '',
      name: json['name'] ?? 'Unknown Country',
      flag: json['flag'],
    );
  }

  Map<String, dynamic> toJson() {
    return {'code': code, 'name': name, 'flag': flag};
  }
}
