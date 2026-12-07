class City {
  final String name;
  final String country;
  final String region;
  final double latitude;
  final double longitude;

  const City({
    required this.name,
    required this.country,
    this.region = '',
    required this.latitude,
    required this.longitude,
  });

  String get title => country.isEmpty ? name : '$name, $country';

  factory City.fromJson(Map<String, dynamic> json) {
    return City(
      name: json['name'] as String,
      country: (json['country'] as String?) ?? '',
      region: (json['admin1'] as String?) ?? '',
      latitude: (json['latitude'] as num).toDouble(),
      longitude: (json['longitude'] as num).toDouble(),
    );
  }
}
