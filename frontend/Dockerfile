# Optimized Dockerfile for Flutter Web using local build
FROM nginx:alpine

# Copy the build output from the local build/web directory
COPY build/web /usr/share/nginx/html

# Expose port 80
EXPOSE 80

# Start Nginx
CMD ["nginx", "-g", "daemon off;"]
