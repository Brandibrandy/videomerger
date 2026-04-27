# Multi-stage Dockerfile for Video Merger
# Stage 1: Build the WAR file
FROM maven:3.9-eclipse-temurin-11 AS builder

WORKDIR /app

# Copy Maven project files
COPY pom.xml .
RUN mvn dependency:go-offline -B

# Copy source code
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
        && \
    apt-get clean && \
    rm -rf /var/lib/apt/lists/* && \
    ffmpeg -version

# Set environment variables (reduced memory for free plan)
ENV CATALINA_HOME=/usr/local/tomcat
ENV JAVA_OPTS="-Xms256m -Xmx512m -Dfile.encoding=UTF-8"
ENV FFMPEG_PATH=/usr/bin/ffmpeg

# ===== ADD JSP COMPILATION DEBUG LOGGING HERE =====
RUN echo 'org.apache.jasper.level = ALL' >> ${CATALINA_HOME}/conf/logging.properties
RUN echo 'org.apache.jasper.compiler.level = ALL' >> ${CATALINA_HOME}/conf/logging.properties
RUN echo 'org.apache.jasper.servlet.level = ALL' >> ${CATALINA_HOME}/conf/logging.properties
RUN echo 'org.apache.jasper.compiler.JspRuntimeContext.level = ALL' >> ${CATALINA_HOME}/conf/logging.properties
RUN echo 'org.apache.jasper.JspCompilationContext.level = ALL' >> ${CATALINA_HOME}/conf/logging.properties

# Also enable catalina debug
RUN echo 'org.apache.catalina.core.ContainerBase.level = ALL' >> ${CATALINA_HOME}/conf/logging.properties
RUN echo 'org.apache.catalina.startup.HostConfig.level = ALL' >> ${CATALINA_HOME}/conf/logging.properties

# Disable the shutdown port
RUN sed -i 's/port="8005"/port="-1"/' ${CATALINA_HOME}/conf/server.xml

# Remove default ROOT app
RUN rm -rf ${CATALINA_HOME}/webapps/*

# Create temporary directories for video processing
RUN mkdir -p /tmp/videomerger/uploads && \
    mkdir -p /tmp/videomerger/outputs && \
    mkdir -p /tmp/videomerger/temp && \
    chmod -R 777 /tmp/videomerger

# Copy WAR from builder stage
COPY --from=builder /app/target/video-merger.war ${CATALINA_HOME}/webapps/ROOT.war

# Expose port
EXPOSE 8080

# Health check
HEALTHCHECK --interval=30s --timeout=10s --start-period=60s --retries=3 \
    CMD curl -f http://localhost:8080/ || exit 1

# Start Tomcat
CMD ["catalina.sh", "run"]