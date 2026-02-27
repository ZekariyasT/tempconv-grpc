import 'package:grpc/grpc_web.dart';
import '../generated/tempconv.pbgrpc.dart';

class GrpcService {
  static final GrpcService _instance = GrpcService._internal();
  late TempConverterClient client;
  late GrpcWebClientChannel channel;

  factory GrpcService() {
    return _instance;
  }

  GrpcService._internal() {
    String host = const String.fromEnvironment('BACKEND_URL');

    if (host.isEmpty || host == 'localhost:50051') {
      // Logic for local testing or when no URL provided
      host = 'localhost:8080';
    }

    print('Connecting to gRPC backend at: $host');

    // Check if host already has a scheme, if not add http://
    final url = host.startsWith('http') ? host : 'http://$host';
    channel = GrpcWebClientChannel.xhr(Uri.parse(url));
    client = TempConverterClient(channel);
  }

  Future<double> convertCelsiusToFahrenheit(double value) async {
    final response =
        await client.celsiusToFahrenheit(TemperatureRequest()..value = value);
    return response.value;
  }

  Future<double> convertFahrenheitToCelsius(double value) async {
    final response =
        await client.fahrenheitToCelsius(TemperatureRequest()..value = value);
    return response.value;
  }

  Future<double> convertCelsiusToKelvin(double value) async {
    final response =
        await client.celsiusToKelvin(TemperatureRequest()..value = value);
    return response.value;
  }

  Future<double> convertKelvinToCelsius(double value) async {
    final response =
        await client.kelvinToCelsius(TemperatureRequest()..value = value);
    return response.value;
  }

  Future<double> convertFahrenheitToKelvin(double value) async {
    final response =
        await client.fahrenheitToKelvin(TemperatureRequest()..value = value);
    return response.value;
  }

  Future<double> convertKelvinToFahrenheit(double value) async {
    final response =
        await client.kelvinToFahrenheit(TemperatureRequest()..value = value);
    return response.value;
  }
}
