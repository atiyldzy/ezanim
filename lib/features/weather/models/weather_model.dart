class WeatherModel {
  final double temperature;
  final int weatherCode;
  
  WeatherModel({
    required this.temperature,
    required this.weatherCode,
  });

  factory WeatherModel.fromJson(Map<String, dynamic> json) {
    return WeatherModel(
      temperature: (json['current_weather']['temperature'] as num).toDouble(),
      weatherCode: json['current_weather']['weathercode'] as int,
    );
  }

  String get weatherDescription {
    switch (weatherCode) {
      case 0: return 'Açık';
      case 1:
      case 2:
      case 3: return 'Parçalı Bulutlu';
      case 45:
      case 48: return 'Sisli';
      case 51:
      case 53:
      case 55: return 'Çisenti';
      case 61:
      case 63:
      case 65: return 'Yağmurlu';
      case 71:
      case 73:
      case 75: return 'Kar Yağışlı';
      case 95:
      case 96:
      case 99: return 'Fırtına';
      default: return 'Bilinmiyor';
    }
  }

  String get weatherIcon {
    switch (weatherCode) {
      case 0: return '☀️';
      case 1:
      case 2:
      case 3: return '⛅';
      case 45:
      case 48: return '🌫️';
      case 51:
      case 53:
      case 55: return '🌧️';
      case 61:
      case 63:
      case 65: return '🌧️';
      case 71:
      case 73:
      case 75: return '❄️';
      case 95:
      case 96:
      case 99: return '⛈️';
      default: return '☁️';
    }
  }
}
