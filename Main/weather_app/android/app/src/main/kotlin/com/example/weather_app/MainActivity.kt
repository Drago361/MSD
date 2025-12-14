package com.example.weather_app

// Flutter activity base class that integrates the Flutter UI with Android.
import io.flutter.embedding.android.FlutterActivity
// Gives access to the Flutter engine so we can register platform channels.
import io.flutter.embedding.engine.FlutterEngine
// MethodChannel allows sending method calls between Dart and native code.
import io.flutter.plugin.common.MethodChannel
// Utility used here to simulate a sensor value. Not required in production.
import kotlin.random.Random

// MainActivity ties the Android side to the Flutter app. We override
// `configureFlutterEngine` to register a `MethodChannel` handler so Dart
// code can invoke platform-specific functionality.
class MainActivity: FlutterActivity() {
    // Channel identifier. Must exactly match the string used on Dart side.
    private val CHANNEL = "com.example.weather_app/sensor"

    // Called when the Flutter engine is attached. We use this hook to
    // set up the MethodChannel and its method call handler.
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        
        // Create a MethodChannel using the engine's binary messenger so
        // messages can be exchanged between Dart and Kotlin/Java.
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).setMethodCallHandler { call, result ->
            // Handle incoming method calls from Dart by method name.
            if (call.method == "getDeviceTemperature") {
                // Example: fetch a (simulated) sensor value on the native side
                val temperature = getBatteryTemperature() // Simulated function
                
                // Return the result back to Dart. Use `success` for normal
                // responses, `error` for failures, and `notImplemented`
                // for unknown methods.
                if (temperature != -1) {
                    result.success(temperature)
                } else {
                    result.error("UNAVAILABLE", "Sensor not available.", null)
                }
            } else {
                // Inform Dart that this method name isn't handled here.
                result.notImplemented()
            }
        }
    }

    // Mock native function to simulate hardware access. In a real app you
    // would query Android system services (e.g., `BatteryManager`) or other
    // sensors and return an actual value.
    private fun getBatteryTemperature(): Int {
        // Simulate a temperature reading between 20 and 45 degrees Celsius.
        return Random.nextInt(20, 45)
    }
}