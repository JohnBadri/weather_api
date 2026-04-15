import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:geolocator/geolocator.dart';

void main() {
  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        appBar: AppBar(
          title: Text('Weather Details'),
          centerTitle: true,
        ),
        body: Center(
          child: WeatherView(),
        ),
      ),
    );
  }
}

class WeatherView extends StatelessWidget {
  WeatherView({super.key});

  final weatherModel = WeatherViewModel();

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: weatherModel,
      builder: (context, child) {
        if (weatherModel.isWaiting) {
          return const CircularProgressIndicator();
        }
        if (weatherModel.errorMessage != null) {
          return Center(child: Text(weatherModel.errorMessage!));
        }
        if (weatherModel.weather != null) {
          return Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'City name is ${weatherModel.weather!.cityName} and Country name is ${weatherModel.weather!.countryCode}',
              ),
              Text(
                'Temp is ${weatherModel.weather!.degCelsius.toStringAsFixed(1)}°C',
              ),
              Text(
                'Weather is ${weatherModel.weather!.weatherType} with ${weatherModel.weather!.weatherDescription}',
              ),
              Text('Wind speed is ${weatherModel.weather!.windSpeed}'),
            ],
          );
        }

        return ElevatedButton(
          onPressed: weatherModel.loadWeather,
          child: const Text('Get Weather'),
        );
      },
    );
  }
}

class Weather {
  final String cityName;
  final String countryCode;
  final double degCelsius;
  final String weatherType;
  final String? weatherDescription;
  final double windSpeed;

  Weather({
    required this.cityName,
    required this.countryCode,
    required this.degCelsius,
    required this.weatherType,
    required this.weatherDescription,
    required this.windSpeed,
  });

  factory Weather.fromJson(Map<String, dynamic> json) {
    return Weather(
      cityName: json['name'],
      countryCode: json['sys']['country'],
      degCelsius: json['main']['temp'] - 273.15,
      weatherType: json['weather'][0]['main'],
      weatherDescription: json['weather'][0]['description'],
      windSpeed: json['wind']['speed'],
    );
  }
}

class WeatherService {
  final String apiKey = '3919ee4b0ccc5c28d6e30672bf6ebc81';

  Future<Weather> fetchWeather() async {
    Position position = await _determinePosition();

    final url = Uri.https('api.openweathermap.org', '/data/2.5/weather', {
      'lat': position.latitude.toString(),
      'lon': position.longitude.toString(),
      'appid': apiKey,
    });

    final response = await http.get(url);

    if (response.statusCode == 200) {
      return Weather.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Failed to load weather data');
    }
  }

  Future<Position> _determinePosition() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) return Future.error('Location services are disabled.');

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        return Future.error('Location permissions are denied');
      }
    }

    return await Geolocator.getCurrentPosition();
  }
}

class WeatherViewModel extends ChangeNotifier {
  final WeatherService service = WeatherService();

  Weather? weather;
  bool isWaiting = false;
  String? errorMessage;

  WeatherViewModel();

  Future<void> loadWeather() async {
    isWaiting = true;
    errorMessage = null;
    notifyListeners();

    try {
      weather = await service.fetchWeather();
    } catch (e) {
      errorMessage = "Something went wrong: $e";
    } finally {
      isWaiting = false;
      notifyListeners();
    }
  }
}
