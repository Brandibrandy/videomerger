# Video Merger Pro

Video Merger Pro is a Java web application for uploading, previewing, ordering, and merging video clips into a downloadable MP4. It runs on Java 11, Maven, Tomcat 9, and FFmpeg.

## What the web app does

- Uploads video files in MP4, AVI, MOV, MKV, WEBM, FLV, WMV, and M4V formats (up to 2 GB per file).
- Shows uploaded clips with previews and detected video details such as duration, resolution, frame rate, and codec.
- Lets you remove individual clips, clear the current session, and drag clips into the order you want.
- Merges two or more clips in the selected order, reports processing progress, and provides the completed MP4 for download.
- Normalizes clips to the first clip's frame size and frame rate, pads different aspect ratios without stretching, fills missing audio with silence, and encodes one continuous H.264/AAC MP4. This high-quality re-encoding is not lossless.
- Includes About, FAQ, Contact, Privacy, and Terms pages.

Uploads and generated files are kept in the application's temporary storage (`/tmp/videomerger`); **Clear All** removes the uploaded files for the current session. No scheduled 24-hour cleanup is currently configured, so remove temporary files manually when they are no longer needed.

## Run locally on Windows with Tomcat

This machine has JDK 25 installed; the project targets Java 11 bytecode. Install JDK 11 or newer if needed, plus:

- Maven 3.8 or later, available as `mvn` on `PATH`
- Apache Tomcat 9
- FFmpeg for Windows

The commands below use the paths found on this machine. The app uses root-relative `/api/...` URLs, so it must be deployed as `ROOT.war`. Stop Tomcat before the first deployment; the backup command preserves its current welcome page.

Run these commands in **Command Prompt (CMD)**:

```cmd
cd /d C:\video-merger
set "JAVA_HOME=C:\Program Files\Java\jdk-25.0.2"
set "CATALINA_HOME=C:\tools\apache-tomcat-9.0.125"
set "FFMPEG_PATH=C:\ffmpeg\bin\ffmpeg.exe"
set "PATH=%JAVA_HOME%\bin;%PATH%"
mvn clean package
if errorlevel 1 exit /b 1
if exist "%CATALINA_HOME%\webapps\ROOT" if not exist "%CATALINA_HOME%\webapps\ROOT-tomcat-default" ren "%CATALINA_HOME%\webapps\ROOT" ROOT-tomcat-default
copy /Y "target\video-merger.war" "%CATALINA_HOME%\webapps\ROOT.war"
if errorlevel 1 exit /b 1
call "%CATALINA_HOME%\bin\startup.bat"
```

The `ren` command backs up the default Tomcat root app once; leave it out on later deployments. After Tomcat starts, open <http://localhost:8080/>. To stop Tomcat from the same CMD window, run:

```cmd
call "%CATALINA_HOME%\bin\shutdown.bat"
```

If FFmpeg is already on `PATH`, you can set `FFMPEG_PATH` to its executable as shown above or omit that line. Set it before starting Tomcat so the application can find FFmpeg.

## Run with Docker Compose

With Docker Desktop running, from the repository directory run:

```cmd
docker compose up --build
```

Open <http://localhost:8080/>. Stop the containers with `Ctrl+C`; to stop and remove the Compose containers later, run `docker compose down`.

## Publish the Docker image with GitHub Actions

The `.github/workflows/dockerhub.yml` workflow builds the existing Dockerfile on pushes and pull requests. Pull requests build the image without logging in or publishing it. Pushes publish to <https://hub.docker.com/r/bmmtechs/videomerger>:

- Every branch push publishes a branch tag and a `sha-<commit>` tag.
- Pushes to the repository's default branch also update `latest`.
- Pushing a version tag such as `v1.2.3` publishes `v1.2.3` and its commit SHA tag.

Before the first push, create a Docker Hub access token with permission to push images. In the GitHub repository, open **Settings → Secrets and variables → Actions → New repository secret**, name it `DOCKERHUB_TOKEN`, and set its value to that token. The workflow uses the Docker Hub username `bmmtechs`.
