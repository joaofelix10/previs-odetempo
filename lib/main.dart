import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

void main() {
  runApp(const WeatherApp());
}

class WeatherApp extends StatelessWidget {
  const WeatherApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Previsão do Tempo',
      theme: ThemeData(
        fontFamily: 'Poppins',
        useMaterial3: true,
      ),
      debugShowCheckedModeBanner: false,
      home: const WeatherPage(),
    );
  }
}

class WeatherPage extends StatefulWidget {
  const WeatherPage({super.key});

  @override
  State<WeatherPage> createState() => _WeatherPageState();
}

class _WeatherPageState extends State<WeatherPage> {
  final TextEditingController _cityController = TextEditingController();
  final String _apiKey = "e35d1032a06d8ee97b236d79647bbe79";

  WeatherData? _weatherData;
  bool _isLoading = false;
  String? _errorMessage;

  Future<void> _fetchWeather() async {
    final String city = _cityController.text.trim();

    if (city.isEmpty) {
      setState(() {
        _errorMessage = "Digite o nome de uma cidade 🌍";
        _weatherData = null;
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
      _weatherData = null;
    });

    final String url = "https://api.openweathermap.org/data/2.5/weather?q=$city&appid=$_apiKey&units=metric&lang=pt_br";

    try {
      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        setState(() {
          _weatherData = WeatherData.fromJson(data);
          _isLoading = false;
        });
      } else if (response.statusCode == 404) {
        setState(() {
          _errorMessage = "Cidade não encontrada 😢\nVerifique o nome digitado";
          _isLoading = false;
        });
      } else {
        setState(() {
          _errorMessage = "Erro ao buscar dados ⚠️\nTente novamente";
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage = "Sem conexão com a internet 🌐\nVerifique sua rede";
        _isLoading = false;
      });
    }
  }

  @override
  void dispose() {
    _cityController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: _weatherData != null
                ? _getWeatherGradient(_weatherData!.iconCode)
                : [Colors.blue.shade700, Colors.purple.shade600],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Header com busca
              Container(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    const Text(
                      '🌤️ Previsão do Tempo',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        shadows: [
                          Shadow(
                            blurRadius: 10,
                            color: Colors.black26,
                            offset: Offset(2, 2),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(30),
                        border: Border.all(color: Colors.white.withOpacity(0.3)),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _cityController,
                              style: const TextStyle(color: Colors.white, fontSize: 16),
                              decoration: InputDecoration(
                                hintText: 'Digite o nome da cidade...',
                                hintStyle: TextStyle(color: Colors.white.withOpacity(0.7)),
                                border: InputBorder.none,
                                contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
                                prefixIcon: const Icon(Icons.location_on, color: Colors.white),
                              ),
                              onSubmitted: (_) => _fetchWeather(),
                            ),
                          ),
                          Container(
                            margin: const EdgeInsets.all(5),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(30),
                            ),
                            child: IconButton(
                              icon: const Icon(Icons.search, color: Colors.blue),
                              onPressed: _fetchWeather,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // Conteúdo principal
              Expanded(
                child: _isLoading
                    ? const _LoadingWidget()
                    : _errorMessage != null
                        ? _ErrorWidget(errorMessage: _errorMessage!)
                        : _weatherData != null
                            ? _WeatherCard(weatherData: _weatherData!)
                            : const _WelcomeWidget(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<Color> _getWeatherGradient(String iconCode) {
    if (iconCode.contains('d')) {
      if (iconCode.contains('01')) return [Colors.blue.shade700, Colors.lightBlue.shade300];
      if (iconCode.contains('02')) return [Colors.blue.shade600, Colors.cyan.shade200];
      if (iconCode.contains('09') || iconCode.contains('10')) return [Colors.grey.shade700, Colors.blueGrey.shade400];
      if (iconCode.contains('11')) return [Colors.grey.shade900, Colors.amber.shade800];
    } else {
      if (iconCode.contains('01')) return [Colors.indigo.shade900, Colors.purple.shade800];
      if (iconCode.contains('02')) return [Colors.indigo.shade800, Colors.blueGrey.shade700];
    }
    return [Colors.blue.shade700, Colors.purple.shade600];
  }
}

class _LoadingWidget extends StatelessWidget {
  const _LoadingWidget();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 60,
            height: 60,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(50),
            ),
            child: const CircularProgressIndicator(
              color: Colors.white,
              strokeWidth: 3,
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'Buscando clima... ☁️',
            style: TextStyle(
              fontSize: 16,
              color: Colors.white.withOpacity(0.9),
            ),
          ),
        ],
      ),
    );
  }
}

class _ErrorWidget extends StatelessWidget {
  final String errorMessage;
  const _ErrorWidget({required this.errorMessage});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        margin: const EdgeInsets.all(30),
        padding: const EdgeInsets.all(25),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.15),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, size: 64, color: Colors.white),
            const SizedBox(height: 16),
            Text(
              errorMessage,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 18, color: Colors.white, height: 1.5),
            ),
          ],
        ),
      ),
    );
  }
}

class _WelcomeWidget extends StatelessWidget {
  const _WelcomeWidget();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        margin: const EdgeInsets.all(30),
        padding: const EdgeInsets.all(25),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.15),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.wb_sunny, size: 64, color: Colors.white),
            const SizedBox(height: 16),
            Text(
              'Digite uma cidade para\ncomeçar a busca',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 18,
                color: Colors.white.withOpacity(0.95),
                height: 1.5,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              '🌍 Ex: São Paulo, London, Tokyo',
              style: TextStyle(
                fontSize: 14,
                color: Colors.white.withOpacity(0.7),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _WeatherCard extends StatelessWidget {
  final WeatherData weatherData;
  const _WeatherCard({required this.weatherData});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Container(
        margin: const EdgeInsets.all(20),
        padding: const EdgeInsets.all(30),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.15),
          borderRadius: BorderRadius.circular(30),
          border: Border.all(color: Colors.white.withOpacity(0.2)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Column(
          children: [
            // Nome da cidade
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.location_city, color: Colors.white, size: 28),
                const SizedBox(width: 8),
                Text(
                  weatherData.cityName,
                  style: const TextStyle(
                    fontSize: 34,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    shadows: [
                      Shadow(blurRadius: 8, color: Colors.black26, offset: Offset(1, 1)),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 5),
            // País (se disponível)
            if (weatherData.country.isNotEmpty)
              Text(
                weatherData.country,
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.white.withOpacity(0.8),
                ),
              ),
            const SizedBox(height: 20),

            // Ícone do clima
            Container(
              width: 140,
              height: 140,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.2),
                    blurRadius: 20,
                    spreadRadius: 5,
                  ),
                ],
              ),
              child: Image.network(
                weatherData.iconUrl,
                width: 100,
                height: 100,
                errorBuilder: (context, error, stackTrace) =>
                    const Icon(Icons.cloud, size: 80, color: Colors.white),
              ),
            ),
            const SizedBox(height: 16),

            // Descrição do clima
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                weatherData.description.toUpperCase(),
                style: const TextStyle(
                  fontSize: 14,
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 1,
                ),
              ),
            ),
            const SizedBox(height: 30),

            // Temperatura
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "${weatherData.temperature.round()}",
                  style: const TextStyle(
                    fontSize: 80,
                    fontWeight: FontWeight.w300,
                    color: Colors.white,
                    shadows: [
                      Shadow(blurRadius: 10, color: Colors.black26),
                    ],
                  ),
                ),
                const Text(
                  "°C",
                  style: TextStyle(
                    fontSize: 40,
                    fontWeight: FontWeight.w300,
                    color: Colors.white70,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 30),

            // Informações extras
            Row(
              children: [
                Expanded(
                  child: _InfoCard(
                    icon: Icons.water_drop,
                    title: "Umidade",
                    value: "${weatherData.humidity}%",
                    color: Colors.blue.shade200,
                  ),
                ),
                const SizedBox(width: 15),
                Expanded(
                  child: _InfoCard(
                    icon: Icons.air,
                    title: "Vento",
                    value: "${weatherData.windSpeed} km/h",
                    color: Colors.green.shade200,
                  ),
                ),
                const SizedBox(width: 15),
                Expanded(
                  child: _InfoCard(
                    icon: Icons.thermostat,
                    title: "Sensação",
                    value: "${weatherData.feelsLike.round()}°C",
                    color: Colors.orange.shade200,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // Atualização
            Text(
              "🌡️ Atualizado agora",
              style: TextStyle(
                fontSize: 12,
                color: Colors.white.withOpacity(0.6),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;
  final Color color;

  const _InfoCard({
    required this.icon,
    required this.title,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.15),
        borderRadius: BorderRadius.circular(15),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 28),
          const SizedBox(height: 8),
          Text(
            title,
            style: TextStyle(
              fontSize: 12,
              color: Colors.white.withOpacity(0.7),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}

// Modelo de dados atualizado
class WeatherData {
  final String cityName;
  final String country;
  final double temperature;
  final double feelsLike;
  final int humidity;
  final double windSpeed;
  final String description;
  final String iconCode;

  WeatherData({
    required this.cityName,
    required this.country,
    required this.temperature,
    required this.feelsLike,
    required this.humidity,
    required this.windSpeed,
    required this.description,
    required this.iconCode,
  });

  String get iconUrl => "https://openweathermap.org/img/wn/$iconCode@4x.png";

  factory WeatherData.fromJson(Map<String, dynamic> json) {
    return WeatherData(
      cityName: json['name'] ?? 'Desconhecido',
      country: json['sys']['country'] ?? '',
      temperature: (json['main']['temp'] as num).toDouble(),
      feelsLike: (json['main']['feels_like'] as num).toDouble(),
      humidity: json['main']['humidity'],
      windSpeed: (json['wind']['speed'] as num).toDouble(),
      description: json['weather'][0]['description'] ?? 'Sem descrição',
      iconCode: json['weather'][0]['icon'] ?? '01d',
    );
  }
}