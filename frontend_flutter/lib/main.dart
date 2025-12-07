import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'dart:async';

void main() => runApp(const RydioApp());

class RydioApp extends StatelessWidget {
  const RydioApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Rydio Fare Estimator',
      theme: ThemeData(
  brightness: Brightness.dark,
  scaffoldBackgroundColor: Colors.black,
  fontFamily: 'Roboto',
  useMaterial3: true,
),

      home: const HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final TextEditingController _distanceController = TextEditingController();
  final TextEditingController _durationController = TextEditingController();

  String? _result;
  String? _error;
  bool _loading = false;

  // ✅ Android Emulator ONLY
  final String backendUrl = 'http://10.0.2.2:8000/estimate_fare';


  @override
  void dispose() {
    _distanceController.dispose();
    _durationController.dispose();
    super.dispose();
  }

  Future<void> calculateFare() async {
    setState(() {
      _error = null;
      _result = null;
      _loading = true;
    });

    final distText = _distanceController.text.trim();
    final durText = _durationController.text.trim();

    final distance = double.tryParse(distText);
    final duration = double.tryParse(durText);

    if (distance == null || duration == null) {
      setState(() {
        _error = "Enter valid numeric values.";
        _loading = false;
      });
      return;
    }

    if (distance < 0 || duration < 0) {
      setState(() {
        _error = "Values must be non-negative.";
        _loading = false;
      });
      return;
    }

    try {
      final body = jsonEncode({
        'distance_km': distance,
        'duration_min': duration,
      });

      final response = await http
          .post(
            Uri.parse(backendUrl),
            headers: {'Content-Type': 'application/json'},
            body: body,
          )
          .timeout(const Duration(seconds: 5));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final fare = data['estimated_fare'];
        setState(() {
          _result = "Estimated Fare: ₹$fare";
        });
      } else {
  final errorData = jsonDecode(response.body);
  setState(() {
    _error = errorData["detail"] ?? "Server error: ${response.statusCode}";
  });
}

    } on TimeoutException {
      setState(() {
        _error = "Backend not responding (timeout).";
      });
    } catch (e) {
      setState(() {
        _error = "Connection error: $e";
      });
    } finally {
      setState(() {
        _loading = false;
      });
    }
  }

@override
Widget build(BuildContext context) {
  return Scaffold(
    body: SafeArea(
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
              boxShadow: const [
                BoxShadow(
                  color: Colors.black38,
                  blurRadius: 20,
                  offset: Offset(0, 10),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Center(
                  child: Text(
                    "Rydio Fare Estimator",
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      color: Colors.black,
                      letterSpacing: 1,
                    ),
                  ),
                ),
                const SizedBox(height: 30),

                const Text(
                  "Distance (km)",
                  style: TextStyle(color: Colors.black54),
                ),
                const SizedBox(height: 6),
                TextField(
                  controller: _distanceController,
                  style: const TextStyle(color: Colors.black),
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: Colors.grey.shade100,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),

                const SizedBox(height: 18),

                const Text(
                  "Duration (minutes)",
                  style: TextStyle(color: Colors.black54),
                ),
                const SizedBox(height: 6),
                TextField(
                  controller: _durationController,
                  style: const TextStyle(color: Colors.black),
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: Colors.grey.shade100,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),

                const SizedBox(height: 28),

                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    onPressed: _loading ? null : calculateFare,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.black,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: _loading
                        ? const CircularProgressIndicator(
                            color: Colors.white,
                          )
                        : const Text(
                            "CALCULATE",
                            style: TextStyle(
                              fontSize: 15,
                              letterSpacing: 1.5,
                              color: Colors.white,
                            ),
                          ),
                  ),
                ),

                const SizedBox(height: 26),

                if (_result != null)
                  Center(
                    child: Text(
                      _result!,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.black,
                      ),
                    ),
                  ),

                if (_error != null)
                  Center(
                    child: Text(
                      _error!,
                      style: const TextStyle(
                        fontSize: 16,
                        color: Colors.red,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

}