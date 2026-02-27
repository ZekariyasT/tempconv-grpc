# TempConv - Temperature Conversion Service with gRPC + Kubernetes

## Architecture
- **Backend**: Go with gRPC + Protocol Buffers. Handles 6 conversion types and provides health/metrics endpoints.
- **Frontend**: Flutter Web app connecting via gRPC-Web.
- **Container Orchestration**: Kubernetes (Google Kubernetes Engine - GKE).
- **Load Testing**: k6 simulating concurrent users.

## Components
- **gRPC Backend**: Port 50051 (Native), Port 8080 (gRPC-Web/HTTP).
- **Flutter Web**: Nginx-served single page application.
- **HPA**: Automatically scales backend pods based on CPU/Memory.

## Local Development
1. `docker-compose up --build`
2. Access frontend at `http://localhost:8081`

## Deployment to GKE
1. Build and push images to GCR.
2. Update `PROJECT_ID` in `k8s/*.yaml`.
3. `kubectl apply -f k8s/`.

## Load Testing
1. Get Backend External IP.
2. `k6 run load-tests/k6-script.js`.
