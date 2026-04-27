# Simple single-stage Dockerfile for Video Merger
FROM tomcat:9.0-jdk11-openjdk-slim

# Install FFmpeg and Maven
RUN apt-get update && \
    apt-get install -y \
        ffmpeg \
        curl \
        maven \
        && \
    apt-get clean

WORKDIR /app

# Copy and build
COPY pom.xml .
RUN mvn dependency:go-offline -B
COPY src ./src
COPY src/main/webapp ./src/main/webapp
RUN mvn clean package -DskipTests

# Deploy WAR
RUN rm -rf /usr/local/tomcat/webapps/*
RUN cp /app/target/video-merger.war /usr/local/tomcat/webapps/ROOT.war

# Create directories
RUN mkdir -p /tmp/videomerger/uploads && \
    mkdir -p /tmp/videomerger/outputs && \
    mkdir -p /tmp/videomerger/temp && \
    chmod -R 777 /tmp/videomerger

# IMPORTANT: Configure Tomcat for Render.com - use same port for shutdown
RUN sed -i 's/port="8005"/port="8080"/' /usr/local/tomcat/conf/server.xml && \
    sed -i 's/shutdown="SHUTDOWN"/shutdown="STOP"/' /usr/local/tomcat/conf/server.xml

ENV JAVA_OPTS="-Xms256m -Xmx512m"
EXPOSE 8080

CMD ["catalina.sh", "run"]