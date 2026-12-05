class Weather {
  const Weather({required this.temperature, required this.windspeed});

  final double temperature;
  final double windspeed;

  factory Weather.fromJson(Map<String, dynamic> json) {
    final current = json['current_weather'];
    return Weather(
      temperature: (current['temperature'] as num).toDouble(),
      windspeed: (current['windspeed'] as num).toDouble(),
    );
  }
}