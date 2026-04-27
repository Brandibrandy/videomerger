# Minimal Dockerfile for Render.com
FROM tomcat:9.0-jdk11-openjdk-slim

RUN apt-get update && \
    apt-get install -y ffmpeg && \
    apt-get clean

# Copy WAR directly (build locally first)
COPY target/video-merger.war /usr/local/tomcat/webapps/ROOT.war

# Create directories
RUN mkdir -p /tmp/videomerger/uploads && \
    mkdir -p /tmp/videomerger/outputs && \
    mkdir -p /tmp/videomerger/temp && \
    chmod -R 777 /tmp/videomerger

# Minimal memory settings
ENV JAVA_OPTS="-Xms128m -Xmx256m -Dfile.encoding=UTF-8"

EXPOSE 8080
CMD ["catalina.sh", "run"]