# Official Lavalink v4 image
FROM ghcr.io/lavalink-devs/lavalink:4

# Copy Lavalink configuration
COPY application.yml /opt/Lavalink/application.yml

# Limit Java heap for Render's 512 MB free instance
ENV JAVA_TOOL_OPTIONS="-Xmx256m"

# Configure server port
ENV SERVER_PORT=10000

EXPOSE 10000