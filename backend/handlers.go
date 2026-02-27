package main

import (
	"context"
	"log"

	pb "tempconv-backend/proto"

	"google.golang.org/grpc/codes"
	"google.golang.org/grpc/status"
)

// server is used to implement tempconv.TempConverterServer.
type server struct {
	pb.UnimplementedTempConverterServer
}

// Validation helper
func validateKelvin(k float64) error {
	if k < 0 {
		return status.Errorf(codes.InvalidArgument, "temperature in Kelvin cannot be negative: %f", k)
	}
	return nil
}

// CelsiusToFahrenheit: (C × 9/5) + 32
func (s *server) CelsiusToFahrenheit(ctx context.Context, in *pb.TemperatureRequest) (*pb.TemperatureResponse, error) {
	log.Printf("Converting %f Celsius to Fahrenheit", in.GetValue())
	result := (in.GetValue() * 9 / 5) + 32
	return &pb.TemperatureResponse{Value: result}, nil
}

// FahrenheitToCelsius: (F - 32) × 5/9
func (s *server) FahrenheitToCelsius(ctx context.Context, in *pb.TemperatureRequest) (*pb.TemperatureResponse, error) {
	log.Printf("Converting %f Fahrenheit to Celsius", in.GetValue())
	result := (in.GetValue() - 32) * 5 / 9
	return &pb.TemperatureResponse{Value: result}, nil
}

// CelsiusToKelvin: C + 273.15
func (s *server) CelsiusToKelvin(ctx context.Context, in *pb.TemperatureRequest) (*pb.TemperatureResponse, error) {
	log.Printf("Converting %f Celsius to Kelvin", in.GetValue())
	result := in.GetValue() + 273.15
	if err := validateKelvin(result); err != nil {
		return nil, err
	}
	return &pb.TemperatureResponse{Value: result}, nil
}

// KelvinToCelsius: K - 273.15
func (s *server) KelvinToCelsius(ctx context.Context, in *pb.TemperatureRequest) (*pb.TemperatureResponse, error) {
	log.Printf("Converting %f Kelvin to Celsius", in.GetValue())
	if err := validateKelvin(in.GetValue()); err != nil {
		return nil, err
	}
	result := in.GetValue() - 273.15
	return &pb.TemperatureResponse{Value: result}, nil
}

// FahrenheitToKelvin: (F - 32) × 5/9 + 273.15
func (s *server) FahrenheitToKelvin(ctx context.Context, in *pb.TemperatureRequest) (*pb.TemperatureResponse, error) {
	log.Printf("Converting %f Fahrenheit to Kelvin", in.GetValue())
	result := (in.GetValue()-32)*5/9 + 273.15
	if err := validateKelvin(result); err != nil {
		return nil, err
	}
	return &pb.TemperatureResponse{Value: result}, nil
}

// KelvinToFahrenheit: (K - 273.15) × 9/5 + 32
func (s *server) KelvinToFahrenheit(ctx context.Context, in *pb.TemperatureRequest) (*pb.TemperatureResponse, error) {
	log.Printf("Converting %f Kelvin to Fahrenheit", in.GetValue())
	if err := validateKelvin(in.GetValue()); err != nil {
		return nil, err
	}
	result := (in.GetValue()-273.15)*9/5 + 32
	return &pb.TemperatureResponse{Value: result}, nil
}

// Check implements the health check RPC
func (s *server) Check(ctx context.Context, in *pb.HealthCheckRequest) (*pb.HealthCheckResponse, error) {
	return &pb.HealthCheckResponse{
		Status: pb.HealthCheckResponse_SERVING,
	}, nil
}
