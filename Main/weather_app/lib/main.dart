// Core Dart async utilities (not strictly required here but commonly used)
import 'dart:async';
// Flutter framework for building UI
import 'package:flutter/material.dart';
// Platform services for invoking native code and handling platform exceptions
import 'package:flutter/services.dart';

// Entry point of the Flutter application. `runApp` inflates the given
// widget and attaches it to the screen.
void main() {
  runApp(const WeatherApp());
}

// --- ARCHITECTURE: MODEL ---
// Simple data model that represents a single weather entry shown in the UI.
// This is immutable and used to populate the list of forecast cards.
class WeatherData {
  // City name (e.g., "London")
  final String city;
  // Human-readable temperature string (e.g., "15°C")
  final String temperature;
  // Short description of the weather (e.g., "Cloudy")
  final String condition;
  // Icon to visually represent the condition
  final IconData icon;

  WeatherData({
    required this.city,
    required this.temperature,
    required this.condition,
    required this.icon,
  });
}

// --- ARCHITECTURE: ROOT WIDGET ---
// Root widget of the app. Uses `MaterialApp` to provide theming and
// navigation scaffolding. `home` is the main screen shown on startup.
class WeatherApp extends StatelessWidget {
  const WeatherApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Weather',
      // App-wide theme settings
      theme: ThemeData(
        primarySwatch: Colors.blueGrey,
        useMaterial3: true,
      ),
      // The main page shown when the app launches
      home: const WeatherHomePage(),
    );
  }
}

// --- STATE MANAGEMENT & ARCHITECTURE: VIEW ---
class WeatherHomePage extends StatefulWidget {
  const WeatherHomePage({super.key});

  @override
  State<WeatherHomePage> createState() => _WeatherHomePageState();
}

class _WeatherHomePageState extends State<WeatherHomePage> {
  // --- FLUTTER CHANNELS: DART SIDE ---
  // Define the channel name. Must match the one in MainActivity.kt
  // `MethodChannel` is used to call platform-specific (native) code
  // from Dart. The name string must match the native side channel id.
  static const platformChannel = MethodChannel('com.example.weather_app/sensor');

  // State variables that drive the UI:
  // `_sensorData` holds the latest string received from native code.
  String _sensorData = 'Waiting for native sensor...';
  // `_isLoading` shows whether an async call is in progress.
  bool _isLoading = false;
  
  // Mock forecast data used to populate the weather list in the UI.
  // In a real app this would be fetched from a network or local DB.
  final List<WeatherData> _forecast = [
    WeatherData(city: "London", temperature: "15°C", condition: "Cloudy", icon: Icons.cloud),
    WeatherData(city: "San Francisco", temperature: "22°C", condition: "Sunny", icon: Icons.wb_sunny),
    WeatherData(city: "Tokyo", temperature: "19°C", condition: "Rainy", icon: Icons.umbrella),
  ];

  @override
  void initState() {
    super.initState();
    // Fetch native data when app starts
    _getNativeSensorData();
  }

  // Asynchronous function that calls into native code via `MethodChannel`.
  // It toggles a loading flag, awaits the native method, handles errors,
  // and updates the widget state with the result.
  Future<void> _getNativeSensorData() async {
    setState(() {
      _isLoading = true; // show loading spinner while awaiting native call
    });

    String sensorReading;
    try {
      // `invokeMethod` calls the platform-specific implementation and
      // returns a result (here expected to be an `int`).
      final int result = await platformChannel.invokeMethod('getDeviceTemperature');
      sensorReading = 'Device Sensor: $result°C';
    } on PlatformException catch (e) {
      // Handle platform exceptions gracefully and show a user-friendly message
      sensorReading = "Failed to get sensor data: '${e.message}'.";
    }

    // Make sure the widget is still in the tree before updating state
    if (!mounted) return;
    setState(() {
      _sensorData = sensorReading;
      _isLoading = false; // hide loading spinner
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Flutter Weather"),
        elevation: 2,
      ),
      body: Column(
        children: [
          // Widget: Top Card showing Native Channel Data
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16.0),
            color: Colors.blueGrey.shade50,
            child: Column(
              children: [
                // Title for the platform channel section
                const Text(
                  "Platform Channel Test",
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey),
                ),
                const SizedBox(height: 10),
                // Show a spinner while loading, otherwise show the sensor data
                _isLoading
                    ? const CircularProgressIndicator()
                    : Text(
                        _sensorData,
                        style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.blueGrey),
                      ),
                const SizedBox(height: 10),
                ElevatedButton.icon(
                  onPressed: _getNativeSensorData,
                  icon: const Icon(Icons.refresh),
                  label: const Text("Refresh Native Data"),
                )
              ],
            ),
          ),
          
          const Divider(height: 1),

          // Widget: List of Weather Cards
          Expanded(
            child: ListView.builder(
              itemCount: _forecast.length,
              itemBuilder: (context, index) {
                final item = _forecast[index];
                // Each forecast item is shown as a `Card` with a `ListTile`.
                // `leading` shows an icon, `title` shows the city name,
                // `subtitle` the condition text, and `trailing` the temperature.
                return Card(
                  margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: ListTile(
                    leading: Icon(item.icon, size: 40, color: Colors.orangeAccent),
                    title: Text(item.city, style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Text(item.condition),
                    trailing: Text(
                      item.temperature,
                      style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w500),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}