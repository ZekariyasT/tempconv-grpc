package main

import (
	"fmt"
	"log"
	"net"
	"net/http"
	"os"
	"os/signal"
	"syscall"

	pb "tempconv-backend/proto"

	"github.com/improbable-eng/grpc-web/go/grpcweb"
	"github.com/prometheus/client_golang/prometheus/promhttp"
	"github.com/rs/cors"
	"google.golang.org/grpc"
	"google.golang.org/grpc/reflection"
)

func main() {
	// gRPC server setup
	s := grpc.NewServer()
	pb.RegisterTempConverterServer(s, &server{})
	reflection.Register(s)

	wrappedGrpc := grpcweb.WrapServer(s,
		grpcweb.WithOriginFunc(func(origin string) bool { return true }), // Allow all origins for simplicity
	)

	// Traditional gRPC server on 50051
	lis, err := net.Listen("tcp", ":50051")
	if err != nil {
		log.Fatalf("failed to listen: %v", err)
	}

	go func() {
		log.Printf("Starting traditional gRPC server on :50051")
		if err := s.Serve(lis); err != nil {
			log.Fatalf("failed to serve: %v", err)
		}
	}()

	// For simplicity, we'll serve gRPC-Web and Metrics/Health on 8080
	mux := http.NewServeMux()
	mux.Handle("/metrics", promhttp.Handler())
	mux.HandleFunc("/health", func(w http.ResponseWriter, r *http.Request) {
		w.WriteHeader(http.StatusOK)
		fmt.Fprintf(w, "OK")
	})

	// Create CORS middleware
	c := cors.New(cors.Options{
		AllowedOrigins: []string{"*"},
		AllowedMethods: []string{"GET", "POST", "OPTIONS"},
		AllowedHeaders: []string{"Content-Type", "x-grpc-web", "x-user-agent"},
		ExposedHeaders: []string{"grpc-status", "grpc-message"},
	})

	httpServer := &http.Server{
		Addr: ":8080",
		Handler: c.Handler(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
			if wrappedGrpc.IsGrpcWebRequest(r) || r.Header.Get("Content-Type") == "application/grpc" {
				wrappedGrpc.ServeHTTP(w, r)
				return
			}
			mux.ServeHTTP(w, r)
		})),
	}

	go func() {
		log.Printf("Starting HTTP server on :8080 (gRPC-Web, metrics, and health)")
		if err := httpServer.ListenAndServe(); err != nil && err != http.ErrServerClosed {
			log.Fatalf("HTTP server failed: %v", err)
		}
	}()

	// Graceful shutdown handling
	stop := make(chan os.Signal, 1)
	signal.Notify(stop, os.Interrupt, syscall.SIGTERM)

	<-stop

	log.Println("Shutting down gracefully...")
	s.GracefulStop()
	httpServer.Close()
	log.Println("Stopped")
}
