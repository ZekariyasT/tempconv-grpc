# Stage 1: Build the Go binary
FROM golang:alpine AS builder

# Set the Working Directory inside the container
WORKDIR /app

# Copy go mod and sum files
COPY go.mod go.sum ./

# Download all dependencies
RUN go mod download

# Copy the source code into the container
COPY . .

# Build the application
# We use GOARCH=amd64 as required by the GKE nodes
RUN CGO_ENABLED=0 GOOS=linux GOARCH=amd64 go build -a -installsuffix cgo -o tempconv-server .

# Stage 2: Final minimal image
FROM alpine:latest

# Add certificates for secure connections
RUN apk --no-cache add ca-certificates

WORKDIR /root/

# Copy the Pre-built binary file from the previous stage
COPY --from=builder /app/tempconv-server .

# Expose ports for gRPC and HTTP (metrics/health)
EXPOSE 50051 8080

# Run the binary
CMD ["./tempconv-server"]
