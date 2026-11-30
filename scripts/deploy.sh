
#!/bin/bash

set -e

IMAGE_NAME="${1:?Image name required}"
IMAGE_TAG="${2:-latest}"

echo "Deploying ${IMAGE_NAME}:${IMAGE_TAG}"

export IMAGE_NAME
export IMAGE_TAG

docker compose pull
docker compose up -d

echo "Deployment completed successfully!"

docker compose ps
