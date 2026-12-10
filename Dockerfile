

FROM ubuntu:22.04

# Install application dependencies
RUN apt-get update && apt-get install -y \
    fortune-mod \
    cowsay \
    netcat-openbsd \
    && rm -rf /var/lib/apt/lists/*

# Add games directory to PATH
ENV PATH="/usr/games:${PATH}"

# Set working directory
WORKDIR /app

# Copy application script
COPY wisecow.sh .

# Make script executable
RUN chmod +x wisecow.sh

# Expose application port
EXPOSE 4499

# Start application
CMD ["./wisecow.sh"]
