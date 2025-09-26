# Multi-stage build for Online Voting System

# Stage 1: Build frontend
FROM node:18-alpine AS frontend-build

WORKDIR /app/frontend

# Copy package files
COPY frontend/package*.json ./

# Install dependencies
RUN npm ci

# Copy source code
COPY frontend/ ./

# Build the application
RUN npm run build

# Stage 2: Build backend
FROM maven:3.8-openjdk-17-slim AS backend-build

WORKDIR /app/backend

# Copy pom.xml first for better caching
COPY backend/pom.xml ./

# Download dependencies (this layer will be cached if pom.xml doesn't change)
RUN mvn dependency:go-offline -B

# Copy source code
COPY backend/src ./src

# Build the application
RUN mvn clean package -DskipTests

# Stage 3: Runtime image
FROM openjdk:17-slim

WORKDIR /app

# Copy built backend jar
COPY --from=backend-build /app/backend/target/*.jar app.jar

# Copy built frontend static files
COPY --from=frontend-build /app/frontend/dist ./static

# Set environment variables
ENV SPRING_DATASOURCE_URL=jdbc:mysql://localhost:3306/my_online
ENV SPRING_DATASOURCE_USERNAME=root
ENV SPRING_DATASOURCE_PASSWORD=Bhargava@123
ENV SPRING_DATASOURCE_DRIVER_CLASS_NAME=com.mysql.cj.jdbc.Driver
ENV SPRING_JPA_HIBERNATE_DDL_AUTO=update
ENV SPRING_JPA_SHOW_SQL=true
ENV SPRING_JPA_PROPERTIES_HIBERNATE_DIALECT=org.hibernate.dialect.MySQL8Dialect
ENV SERVER_PORT=4000

# Expose port
EXPOSE 4000

# Run the application
CMD ["java", "-jar", "app.jar"]