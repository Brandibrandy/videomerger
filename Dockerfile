# Multi-stage Dockerfile for Video Merger
# Stage 1: Build the WAR file
FROM maven:3.9-eclipse-temurin-11 AS builder

WORKDIR /app

# Copy Maven project files
COPY pom.xml .
RUN mvn dependency:go-offline -B

# Copy source code and web files
COPY src ./src
COPY src/main/webapp ./src/main/webapp

# Build the WAR file
RUN mvn clean package -DskipTests

# Stage 2: Run the application
FROM tomcat:9.0-jdk11-openjdk-slim

# Install FFmpeg and dependencies
RUN apt-get update && \
    apt-get install -y \
        ffmpeg \
        curl \
        wget \
        ca-certificates \
        && \
    apt-get clean && \
    rm -rf /var/lib/apt/lists/*

# Set environment variables
ENV CATALINA_HOME=/usr/local/tomcat
ENV JAVA_OPTS="-Xms1024m -Xmx2048m -Dfile.encoding=UTF-8"
ENV FFMPEG_PATH=/usr/bin/ffmpeg

# Disable shutdown port for security
RUN sed -i 's/port="8005"/port="-1"/' ${CATALINA_HOME}/conf/server.xml

# Remove default ROOT app
RUN rm -rf ${CATALINA_HOME}/webapps/*

# Create directories for video processing
RUN mkdir -p /data/videomerger/uploads && \
    mkdir -p /data/videomerger/outputs && \
    mkdir -p /data/videomerger/temp && \
    chmod -R 777 /data/videomerger

# Copy WAR from builder stage and rename to ROOT.war
COPY --from=builder /app/target/video-merger.war ${CATALINA_HOME}/webapps/ROOT.war

# Fix permissions
RUN chmod -R 777 ${CATALINA_HOME}/logs && \
    chmod -R 777 ${CATALINA_HOME}/temp && \
    chmod -R 777 ${CATALINA_HOME}/work

# Health check
HEALTHCHECK --interval=30s --timeout=10s --start-period=90s --retries=5 \
    CMD curl -f http://localhost:8080/ || exit 1

# Expose port
EXPOSE 8080

# Start Tomcat
CMD ["catalina.sh", "run"]