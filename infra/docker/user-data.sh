#!/bin/bash
set -e

# Variables from Terraform
SSM_PREFIX="${ssm_parameter_prefix}"
AWS_REGION="${aws_region}"

# Update system
yum update -y

# Install Docker
yum install -y docker
systemctl start docker
systemctl enable docker
usermod -a -G docker ec2-user

# Install Docker Compose
curl -L "https://github.com/docker/compose/releases/latest/download/docker-compose-$(uname -s)-$(uname -m)" -o /usr/local/bin/docker-compose
chmod +x /usr/local/bin/docker-compose
ln -s /usr/local/bin/docker-compose /usr/bin/docker-compose

# Install AWS CLI v2 (if not already installed)
if ! command -v aws &> /dev/null; then
    curl "https://awscli.amazonaws.com/awscli-exe-linux-x86_64.zip" -o "awscliv2.zip"
    yum install -y unzip
    unzip awscliv2.zip
    ./aws/install
    rm -rf aws awscliv2.zip
fi

# Create application directory
mkdir -p /opt/appflowy
cd /opt/appflowy

# Create script to fetch SSM parameters and create .env file
cat > /opt/appflowy/fetch-config.sh << 'EOF'
#!/bin/bash
set -e

SSM_PREFIX="${SSM_PREFIX}"
AWS_REGION="${AWS_REGION}"

# Function to get SSM parameter
get_ssm_param() {
    local param_name=$1
    local param_type=$2
    
    if [ "$param_type" = "SecureString" ]; then
        aws ssm get-parameter --name "$param_name" --with-decryption --region "$AWS_REGION" --query 'Parameter.Value' --output text 2>/dev/null || echo ""
    else
        aws ssm get-parameter --name "$param_name" --region "$AWS_REGION" --query 'Parameter.Value' --output text 2>/dev/null || echo ""
    fi
}

# Export variables for use in script
export SSM_PREFIX AWS_REGION

# Fetch all parameters and create .env file
cat > /opt/appflowy/.env << ENVEOF
# Database Configuration
DATABASE_HOST=$(get_ssm_param "${SSM_PREFIX}/database/host" "String")
DATABASE_PORT=$(get_ssm_param "${SSM_PREFIX}/database/port" "String")
DATABASE_NAME=$(get_ssm_param "${SSM_PREFIX}/database/name" "String")
DATABASE_USERNAME=$(get_ssm_param "${SSM_PREFIX}/database/username" "String")
DATABASE_PASSWORD=$(get_ssm_param "${SSM_PREFIX}/database/password" "SecureString")

# AWS Configuration
AWS_REGION=$(get_ssm_param "${SSM_PREFIX}/aws/region" "String")
ENVEOF

# Add optional parameters if they exist
CLOUD_URL=$(get_ssm_param "${SSM_PREFIX}/app/cloud_url" "String")
if [ -n "$CLOUD_URL" ]; then
    echo "APPFLOWY_CLOUD_URL=$CLOUD_URL" >> /opt/appflowy/.env
fi

WS_URL=$(get_ssm_param "${SSM_PREFIX}/app/ws_url" "String")
if [ -n "$WS_URL" ]; then
    echo "APPFLOWY_CLOUD_WS_BASE_URL=$WS_URL" >> /opt/appflowy/.env
fi

GOTRUE_URL=$(get_ssm_param "${SSM_PREFIX}/app/gotrue_url" "String")
if [ -n "$GOTRUE_URL" ]; then
    echo "APPFLOWY_CLOUD_GOTRUE_URL=$GOTRUE_URL" >> /opt/appflowy/.env
fi

AWS_ACCESS_KEY=$(get_ssm_param "${SSM_PREFIX}/aws/access_key_id" "SecureString")
if [ -n "$AWS_ACCESS_KEY" ]; then
    echo "AWS_ACCESS_KEY_ID=$AWS_ACCESS_KEY" >> /opt/appflowy/.env
fi

AWS_SECRET_KEY=$(get_ssm_param "${SSM_PREFIX}/aws/secret_access_key" "SecureString")
if [ -n "$AWS_SECRET_KEY" ]; then
    echo "AWS_SECRET_ACCESS_KEY=$AWS_SECRET_KEY" >> /opt/appflowy/.env
fi

SENTRY_DSN=$(get_ssm_param "${SSM_PREFIX}/app/sentry_dsn" "SecureString")
if [ -n "$SENTRY_DSN" ]; then
    echo "SENTRY_DSN=$SENTRY_DSN" >> /opt/appflowy/.env
fi

chmod 600 /opt/appflowy/.env
EOF

chmod +x /opt/appflowy/fetch-config.sh

# Copy docker-compose.yml (will be updated by deployment script)
# Create a placeholder that will be replaced during deployment
cat > /opt/appflowy/docker-compose.yml << 'COMPOSEEOF'
version: "3.8"

services:
  appflowy:
    image: PLACEHOLDER_ECR_IMAGE
    container_name: appflowy
    restart: unless-stopped
    env_file:
      - .env
    environment:
      - DATABASE_URL=postgresql://${DATABASE_USERNAME}:${DATABASE_PASSWORD}@${DATABASE_HOST}:${DATABASE_PORT}/${DATABASE_NAME}
      - APPFLOWY_CLOUD_URL=${APPFLOWY_CLOUD_URL:-}
      - APPFLOWY_CLOUD_WS_BASE_URL=${APPFLOWY_CLOUD_WS_BASE_URL:-}
      - APPFLOWY_CLOUD_GOTRUE_URL=${APPFLOWY_CLOUD_GOTRUE_URL:-}
      - AWS_ACCESS_KEY_ID=${AWS_ACCESS_KEY_ID:-}
      - AWS_SECRET_ACCESS_KEY=${AWS_SECRET_ACCESS_KEY:-}
      - AWS_REGION=${AWS_REGION:-us-east-1}
      - SENTRY_DSN=${SENTRY_DSN:-}
    ports:
      - "80:80"
      - "443:443"
    volumes:
      - appflowy_data:/app/data
      - appflowy_config:/app/config
    networks:
      - appflowy_network
    healthcheck:
      test: ["CMD", "curl", "-f", "http://localhost:80/health"]
      interval: 30s
      timeout: 10s
      retries: 3
      start_period: 40s
    logging:
      driver: "json-file"
      options:
        max-size: "10m"
        max-file: "3"

volumes:
  appflowy_data:
    driver: local
  appflowy_config:
    driver: local

networks:
  appflowy_network:
    driver: bridge
COMPOSEEOF

# Note: The ECR image will be set during deployment via GitHub Actions
# For initial setup, we'll wait for the first deployment

# Wait for SSM parameters to be available (RDS needs time to be created)
echo "Waiting for SSM parameters to be available..."
sleep 30

# Fetch configuration
/opt/appflowy/fetch-config.sh

# Note: Docker Compose will be started by the deployment workflow
# The initial setup will wait for the ECR image to be available
# For now, we'll just ensure Docker is ready
echo "Docker setup complete. Waiting for deployment..."

# Create a systemd service to ensure Docker Compose starts on boot
cat > /etc/systemd/system/appflowy.service << 'SERVICEEOF'
[Unit]
Description=AppFlowy Docker Compose
Requires=docker.service
After=docker.service

[Service]
Type=oneshot
RemainAfterExit=yes
WorkingDirectory=/opt/appflowy
ExecStart=/usr/local/bin/docker-compose up -d
ExecStop=/usr/local/bin/docker-compose down
TimeoutStartSec=0

[Install]
WantedBy=multi-user.target
SERVICEEOF

systemctl daemon-reload
systemctl enable appflowy.service

# Log completion
echo "AppFlowy setup completed at $(date)" >> /var/log/appflowy-setup.log

