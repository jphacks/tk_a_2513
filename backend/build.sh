#!/bin/zsh

set -e

echo "Docker Compose down"
docker compose down

echo "build now..."
docker buildx build --platform linux/amd64 -t tunagari-backend:latest -f app/Dockerfile . --load

echo "save as tar..."
docker save tunagari-backend:latest > tunagari-backend-image.tar

echo "uploading..."
scp tunagari-backend-image.tar ubuntu@oci:/home/ubuntu/projects/tunagari