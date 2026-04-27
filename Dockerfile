# Simple single-stage Dockerfile for Video Merger
FROM tomcat:9.0-jdk11-openjdk-slim

# Install FFmpeg, Maven, and dependencies
RUN apt-get update && \
    apt-get install -y \
        ffmpeg \
        curl \
        maven \
        && \
    apt-get clean && \
    rm -rf /var/lib/apt/lists/*

# Set working directory
WORKDIR /app

# Copy Maven project files
COPY pom.xml .

# Download dependencies
RUN mvn dependency:go-offline -B

# Copy source code
COPY src ./src
COPY src/main/webapp ./src/main/webapp

# Build the WAR file
RUN mvn clean package -DskipTests

# Remove default Tomcat ROOT app
RUN rm -rf /usr/local/tomcat/webapps/*

# Copy built WAR to Tomcat webapps (no --from needed in single stage)
RUN cp /app/target/video-merger.war /usr/local/tomcat/webapps/ROOT.war

# Create directories for video processing
RUN mkdir -p /tmp/videomerger/uploads && \
    mkdir -p /tmp/videomerger/outputs && \
    mkdir -p /tmp/videomerger/temp && \
    chmod -R 777 /tmp/videomerger

# Set environment variables
ENV JAVA_OPTS="-Xms256m -Xmx512m -Dfile.encoding=UTF-8"
ENV FFMPEG_PATH=/usr/bin/ffmpeg

# Health check
HEALTHCHECK --interval=30s --timeout=10s --start-period=120s --retries=5 \
    CMD curl -f http://localhost:8080/ || exit 1

# Expose port
EXPOSE 8080

# Start Tomcat
CMD ["catalina.sh", "run"]