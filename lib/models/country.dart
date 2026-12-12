class Country {
  const Country({
    required this.name,
    required this.capital,
    required this.flagUrl,
    required this.region,
    required this.population,
    required this.lat,
    required this.lng,
    required this.currency,
    required this.area,
  });

  final String name;
  final String capital;
  final String flagUrl;
  final String region;
  final int population;
  final double lat;
  final double lng;
  final String currency;
  final double area;

  factory Country.fromJson(Map<String, dynamic> json) {
    final capitals = json['capitals'] as List? ?? [];
    final currencies = json['currencies'] as List? ?? [];

    return Country(
      name: json['names']['common'],
      capital: capitals.isEmpty ? 'No capital' : capitals[0]['name'],
      flagUrl: json['flag']['url_png'],
      region: json['region'] ?? '',
      population: json['population'] ?? 0,
      lat: (json['coordinates']['lat'] as num).toDouble(),
      lng: (json['coordinates']['lng'] as num).toDouble(),
      currency: currencies.isEmpty ? '' : currencies[0]['code'],
      area: (json['area']?['kilometers'] as num?)?.toDouble() ?? 0,
    );
  }
}