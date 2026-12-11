# tripbook: the Lab 1.5 image
FROM ubuntu:24.04

LABEL org.opencontainers.image.title="tripbook" \
      org.opencontainers.image.description="Travel search demo app for the Docker Day 1 labs"

# One RUN: update, install and clean up in the same layer
RUN apt-get update \
 && apt-get install -y --no-install-recommends python3 \
 && rm -rf /var/lib/apt/lists/*

WORKDIR /app
COPY app/ .

ENV PORT=8080 \
    GREETING="Welcome to tripbook"
EXPOSE 8080

# Run as the image's unprivileged user, not root
USER ubuntu

CMD ["python3", "server.py"]
