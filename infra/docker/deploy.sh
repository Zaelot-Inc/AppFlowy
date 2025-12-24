#!/bin/bash
set -e

# Script to deploy AppFlowy on EC2
# This script updates docker-compose.yml with the new ECR image and restarts services

ECR_IMAGE="${1:-}"
if [ -z "$ECR_IMAGE" ]; then
    echo "Error: ECR image URL is required"
    echo "Usage: $0 <ecr-image-url>"
    exit 1
fi

cd /opt/appflowy

# Login to ECR (if not already logged in)
ECR_REGISTRY=$(echo $ECR_IMAGE | cut -d'/' -f1)
aws ecr get-login-password --region ${AWS_REGION:-us-east-1} | docker login --username AWS --password-stdin "$ECR_REGISTRY" || true

# Update docker-compose.yml with new image
sed -i "s|image:.*|image: ${ECR_IMAGE}|g" docker-compose.yml

# Pull latest image
echo "Pulling latest image: $ECR_IMAGE"
docker-compose pull appflowy

# Restart services with new image
echo "Restarting services..."
docker-compose up -d --force-recreate appflowy

# Wait for service to be healthy
echo "Waiting for service to be healthy..."
sleep 10

# Check service status
docker-compose ps

# Show logs
echo "Recent logs:"
docker-compose logs --tail=50 appflowy

echo "Deployment completed successfully!"

