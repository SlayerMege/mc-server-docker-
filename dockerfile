# Base image
FROM debian:stable-slim

# Install dependencies
RUN apt-get update && \
    apt-get install -y git cmake build-essential pkg-config libjson-c-dev libwebsockets-dev wget curl unzip bash sudo && \
    apt-get clean && rm -rf /var/lib/apt/lists/*

# Build ttyd (web terminal)
RUN git clone https://github.com/tsl0922/ttyd.git /tmp/ttyd && \
    mkdir /tmp/ttyd/build && cd /tmp/ttyd/build && \
    cmake .. && make && make install && \
    rm -rf /tmp/ttyd

# Install FileBrowser (web file manager)
RUN wget https://github.com/filebrowser/filebrowser/releases/download/v2.23.0/linux-amd64-filebrowser.tar.gz && \
    tar -xvzf linux-amd64-filebrowser.tar.gz && mv filebrowser /usr/local/bin/ && chmod +x /usr/local/bin/filebrowser && \
    rm linux-amd64-filebrowser.tar.gz

# Set working directory
WORKDIR /root

# Expose port Render provides
EXPOSE 8080

# Use $PORT for Render compatibility
ENV PORT 8080

# Start both ttyd (terminal) and FileBrowser (files) via supervisor
RUN apt-get update && apt-get install -y supervisor && rm -rf /var/lib/apt/lists/*

COPY supervisord.conf /etc/supervisor/conf.d/supervisord.conf

CMD ["/usr/bin/supervisord"]
