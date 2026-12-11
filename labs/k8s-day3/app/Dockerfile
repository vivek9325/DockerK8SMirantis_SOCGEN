# tripbook 2: the Day 3 multi-tier app. Build twice, as 2.0 and 2.1:
#   docker build --build-arg VERSION=2.0 -t <your-id>/tripbook:2.0 .
#   docker build --build-arg VERSION=2.1 --build-arg GREETING="Welcome back to tripbook" -t <your-id>/tripbook:2.1 .
FROM ubuntu:24.04
RUN apt-get update \
 && apt-get install -y --no-install-recommends python3 \
 && rm -rf /var/lib/apt/lists/*
WORKDIR /app
COPY server.py journeys.json ./
ARG VERSION=2.0
ARG GREETING="Welcome to tripbook"
ENV VERSION=${VERSION} GREETING=${GREETING} MODE=web PYTHONUNBUFFERED=1
LABEL org.opencontainers.image.title="tripbook" org.opencontainers.image.version="${VERSION}"
EXPOSE 8080 8081
USER ubuntu
CMD ["python3", "server.py"]
