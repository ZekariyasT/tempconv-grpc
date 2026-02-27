import grpc from 'k6/net/grpc';
import { check, sleep } from 'k6';

// Load test configuration
export const options = {
  stages: [
    { duration: '1m', target: 50 },   // Ramp up to 50 users
    { duration: '2m', target: 50 },   // Stay at 50 users
    { duration: '1m', target: 100 },  // Ramp up to 100 users
    { duration: '2m', target: 100 },  // Stay at 100 users
    { duration: '1m', target: 200 },  // Ramp up to 200 users
    { duration: '2m', target: 200 },  // Stay at 200 users
    { duration: '1m', target: 0 },    // Ramp down
  ],
  thresholds: {
    'grpc_req_duration': ['p(95)<500', 'p(99)<1000'], // 95% under 500ms, 99% under 1s
    'grpc_req_failed': ['rate<0.01'],  // Less than 1% errors
  },
};

const client = new grpc.Client();
client.load(['../proto'], 'tempconv.proto');

export default function () {
  // Connect to backend (standard gRPC port)
  client.connect('BACKEND_IP:50051', { plaintext: true });

  // Test different conversions
  const conversions = [
    { method: 'CelsiusToFahrenheit', data: { value: 100 } },
    { method: 'FahrenheitToCelsius', data: { value: 212 } },
    { method: 'CelsiusToKelvin', data: { value: 0 } },
    { method: 'KelvinToCelsius', data: { value: 273.15 } },
  ];

  conversions.forEach(conv => {
    const response = client.invoke(`tempconv.TempConverter/${conv.method}`, conv.data);
    
    check(response, {
      'status is OK': (r) => r && r.status === grpc.StatusOK,
      'response has value': (r) => r && r.message && r.message.value !== undefined,
    });
  });

  client.close();
  sleep(1); // Wait 1 second between iterations
}
