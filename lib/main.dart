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
    return const MaterialApp(
      home: Scaffold(
        body: Center(
          child: Text('Hello World!'),
        ),
      ),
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
