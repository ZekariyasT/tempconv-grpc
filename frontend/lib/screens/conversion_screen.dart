import 'package:flutter/material.dart';
import '../services/grpc_service.dart';

class ConversionScreen extends StatefulWidget {
  const ConversionScreen({super.key});

  @override
  State<ConversionScreen> createState() => _ConversionScreenState();
}

class _ConversionScreenState extends State<ConversionScreen> {
  final TextEditingController _controller = TextEditingController();
  String _selectedConversion = 'Celsius to Fahrenheit';
  String _result = '';
  bool _isLoading = false;

  final List<String> _conversions = [
    'Celsius to Fahrenheit',
    'Fahrenheit to Celsius',
    'Celsius to Kelvin',
    'Kelvin to Celsius',
    'Fahrenheit to Kelvin',
    'Kelvin to Fahrenheit',
  ];

  Future<void> _convert() async {
    if (_controller.text.isEmpty) return;

    setState(() {
      _isLoading = true;
      _result = '';
    });

    try {
      final value = double.parse(_controller.text);
      double convertedValue;

      switch (_selectedConversion) {
        case 'Celsius to Fahrenheit':
          convertedValue =
              await GrpcService().convertCelsiusToFahrenheit(value);
          break;
        case 'Fahrenheit to Celsius':
          convertedValue =
              await GrpcService().convertFahrenheitToCelsius(value);
          break;
        case 'Celsius to Kelvin':
          convertedValue = await GrpcService().convertCelsiusToKelvin(value);
          break;
        case 'Kelvin to Celsius':
          convertedValue = await GrpcService().convertKelvinToCelsius(value);
          break;
        case 'Fahrenheit to Kelvin':
          convertedValue = await GrpcService().convertFahrenheitToKelvin(value);
          break;
        case 'Kelvin to Fahrenheit':
          convertedValue = await GrpcService().convertKelvinToFahrenheit(value);
          break;
        default:
          throw Exception('Invalid conversion selected');
      }

      setState(() {
        _result = 'Result: ${convertedValue.toStringAsFixed(2)}';
      });
    } catch (e) {
      setState(() {
        _result = 'Error: ${e.toString()}';
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('TempConv gRPC'),
        elevation: 10,
      ),
      body: Center(
        child: Container(
          constraints: const BoxConstraints(maxWidth: 500),
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Card(
                elevation: 8,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16)),
                child: Padding(
                  padding: const EdgeInsets.all(32.0),
                  child: Column(
                    children: [
                      TextField(
                        controller: _controller,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Enter Temperature',
                          border: OutlineInputBorder(),
                          prefixIcon: Icon(Icons.thermostat),
                        ),
                      ),
                      const SizedBox(height: 20),
                      DropdownButtonFormField<String>(
                        value: _selectedConversion,
                        decoration: const InputDecoration(
                          labelText: 'Conversion Type',
                          border: OutlineInputBorder(),
                        ),
                        items: _conversions.map((String value) {
                          return DropdownMenuItem<String>(
                            value: value,
                            child: Text(value),
                          );
                        }).toList(),
                        onChanged: (newValue) {
                          setState(() {
                            _selectedConversion = newValue!;
                          });
                        },
                      ),
                      const SizedBox(height: 30),
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton(
                          onPressed: _isLoading ? null : _convert,
                          style: ElevatedButton.styleFrom(
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12)),
                          ),
                          child: _isLoading
                              ? const CircularProgressIndicator(
                                  color: Colors.white)
                              : const Text('CONVERT',
                                  style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold)),
                        ),
                      ),
                      const SizedBox(height: 30),
                      Text(
                        _result,
                        style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: Colors.blueAccent),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
