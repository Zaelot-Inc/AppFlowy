# AppFlowy Infrastructure on AWS

This directory contains Terraform configuration to deploy AppFlowy on AWS EC2 with Docker Compose, RDS PostgreSQL database, and AWS SSM Parameter Store for configuration management.

## Architecture

- **EC2 Instance**: Hosts the AppFlowy application using Docker Compose
- **RDS PostgreSQL**: Managed database for AppFlowy
- **SSM Parameter Store**: Secure storage for configuration and secrets
- **IAM Roles**: EC2 instance role with permissions to read SSM parameters
- **Security Groups**: Network security for EC2 and RDS

## Prerequisites

1. **AWS Account** with appropriate permissions
2. **Terraform** >= 1.0 installed
3. **AWS CLI** configured with credentials
4. **Git** (for cloning the repository)

## Setup Instructions

### 0. Configure GitHub Secrets (for CI/CD)

If using GitHub Actions for deployment, configure the following secrets in your GitHub repository:

1. Go to **Settings** > **Secrets and variables** > **Actions**
2. Add the following secrets:
   - `AWS_ACCESS_KEY_ID` - Your AWS access key ID
   - `AWS_SECRET_ACCESS_KEY` - Your AWS secret access key

### 1. Configure Terraform Variables

Copy the example variables file and customize it:

```bash
cd infra/terraform
cp terraform.tfvars.example terraform.tfvars
```

Edit `terraform.tfvars` with your specific values:

- **aws_region**: Your preferred AWS region
- **ec2_key_pair_name**: Your SSH key pair name (optional but recommended)
- **allowed_cidr_blocks**: Restrict HTTP/HTTPS access (important for production!)
- **allowed_ssh_cidr_blocks**: Restrict SSH access to your IP address
- **appflowy_cloud_url**: If using AppFlowy Cloud mode (optional)
- Other variables as needed

### 2. Initialize Terraform

```bash
cd infra/terraform
terraform init
```

### 3. Review the Plan

```bash
terraform plan
```

Review the changes that will be made to ensure everything looks correct.

### 4. Apply the Infrastructure

```bash
terraform apply
```

Type `yes` when prompted to confirm.

### 5. Update SSM Parameters (if needed)

After the infrastructure is created, you may need to update SSM parameters with actual values:

```bash
# Example: Update a parameter
aws ssm put-parameter \
  --name "/appflowy/app/cloud_url" \
  --value "https://your-cloud-url.com" \
  --type "String" \
  --overwrite \
  --region us-east-1
```

### 6. Access the Application

After deployment, get the EC2 public IP:

```bash
terraform output ec2_instance_public_ip
```

Then access the application at `http://<ec2-public-ip>`.

## GitHub Actions Deployment

The repository includes a GitHub Actions workflow (`.github/workflows/terraform_deploy.yml`) that automates Terraform deployment.

### Automatic Workflow Triggers

- **On Push**: When changes are pushed to `infra/` directory on `main` or `develop` branches:

  - Validates Terraform code
  - Creates a plan
  - For `main` branch: Automatically applies changes (after manual approval for production)

- **On Pull Request**: When a PR is opened with changes to `infra/`:
  - Validates Terraform code
  - Creates a plan and comments on the PR

### Manual Workflow Dispatch

You can manually trigger the workflow:

1. Go to **Actions** > **Terraform Deploy** > **Run workflow**
2. Select:
   - **Environment**: `dev`, `staging`, or `prod`
   - **Action**: `plan`, `apply`, or `destroy`
3. Click **Run workflow**

### Workflow Jobs

1. **terraform-validate**: Validates Terraform syntax and configuration
2. **terraform-plan**: Creates a Terraform execution plan
3. **terraform-apply**: Applies the infrastructure (requires approval for production)
4. **build-and-push-docker**: Builds AppFlowy Docker image and pushes to ECR
5. **deploy-app**: Deploys the new Docker image to EC2 instance
6. **terraform-destroy**: Destroys infrastructure (manual trigger only)

### Application Deployment Flow

When changes are pushed to `main` branch or workflow is manually triggered:

1. **Infrastructure**: Terraform creates/updates AWS resources (EC2, RDS, ECR, etc.)
2. **Build**: Docker image is built from the latest code
3. **Push**: Image is pushed to Amazon ECR with tags: `latest`, `sha`, and `branch-name`
4. **Deploy**: New image is deployed to EC2 instance:
   - Updates `docker-compose.yml` with new image URL
   - Pulls latest image from ECR
   - Restarts containers with zero-downtime
   - Verifies deployment health

### Environment Protection

For production deployments, GitHub Environments can be configured to require manual approval:

- Go to **Settings** > **Environments** > **New environment**
- Create environments: `dev`, `staging`, `prod`
- For `prod`, enable **Required reviewers** for additional safety

## Configuration

### SSM Parameters

The following SSM parameters are automatically created:

- `/appflowy/database/host` - RDS endpoint
- `/appflowy/database/port` - Database port (5432)
- `/appflowy/database/name` - Database name
- `/appflowy/database/username` - Database username
- `/appflowy/database/password` - Database password (SecureString)
- `/appflowy/aws/region` - AWS region

Optional parameters (created if variables are set):

- `/appflowy/app/cloud_url` - AppFlowy Cloud URL
- `/appflowy/app/ws_url` - WebSocket URL
- `/appflowy/app/gotrue_url` - GoTrue URL
- `/appflowy/aws/access_key_id` - AWS Access Key (SecureString)
- `/appflowy/aws/secret_access_key` - AWS Secret Key (SecureString)
- `/appflowy/app/sentry_dsn` - Sentry DSN (SecureString)

### EC2 User Data

The EC2 instance automatically:

1. Installs Docker and Docker Compose
2. Installs AWS CLI
3. Fetches configuration from SSM Parameter Store
4. Creates environment file from SSM parameters
5. Starts Docker Compose services
6. Sets up systemd service for auto-start on boot

## Docker Compose

The Docker Compose configuration is located at `infra/docker/docker-compose.yml`. The EC2 user data script copies this file to the instance and uses it to start the services.

## Monitoring and Logs

### EC2 Logs

SSH into the EC2 instance to view logs:

```bash
# View setup logs
sudo cat /var/log/appflowy-setup.log

# View Docker Compose logs
cd /opt/appflowy
sudo docker-compose logs -f
```

### RDS Logs

RDS logs are automatically exported to CloudWatch. View them in the AWS Console under RDS > Logs & events.

## Troubleshooting

### EC2 Instance Not Starting Services

1. SSH into the instance:

   ```bash
   ssh -i your-key.pem ec2-user@<ec2-public-ip>
   ```

2. Check the setup log:

   ```bash
   sudo cat /var/log/appflowy-setup.log
   ```

3. Check Docker status:

   ```bash
   sudo systemctl status docker
   ```

4. Check Docker Compose:

   ```bash
   cd /opt/appflowy
   sudo docker-compose ps
   sudo docker-compose logs
   ```

5. Manually fetch configuration:
   ```bash
   cd /opt/appflowy
   sudo ./fetch-config.sh
   ```

### Cannot Connect to RDS

1. Verify security group rules allow EC2 to access RDS (port 5432)
2. Check RDS endpoint is correct in SSM parameters
3. Verify RDS instance is in "available" state

### SSM Parameters Not Accessible

1. Verify IAM role is attached to EC2 instance
2. Check IAM policy allows `ssm:GetParameter` actions
3. Verify parameter names match the prefix configured

## Cleanup

To destroy all resources:

```bash
cd infra/terraform
terraform destroy
```

**Warning**: This will delete all resources including the RDS database and all data!

## Security Best Practices

1. **Restrict Security Groups**: Update `allowed_cidr_blocks` and `allowed_ssh_cidr_blocks` to specific IPs
2. **Use SSH Keys**: Always configure `ec2_key_pair_name` for SSH access
3. **Enable RDS Deletion Protection**: Set `environment = "prod"` to enable deletion protection
4. **Use Private Subnets**: Consider moving EC2 to private subnet with NAT Gateway (future enhancement)
5. **Rotate Secrets**: Regularly rotate database passwords and API keys
6. **Enable CloudWatch Alarms**: Set up monitoring and alerting for critical resources

## Cost Estimation

Approximate monthly costs (us-east-1):

- EC2 t3.medium: ~$30/month
- RDS db.t3.micro: ~$15/month
- EBS Storage (30GB): ~$3/month
- Data Transfer: Variable

Total: ~$50/month (excluding data transfer)

## Next Steps

- [ ] Set up CloudWatch alarms
- [ ] Configure SSL/TLS certificate (ACM + ALB)
- [ ] Set up automated backups
- [ ] Implement CI/CD pipeline
- [ ] Add monitoring and logging (CloudWatch, ELK, etc.)
- [ ] Scale horizontally with multiple EC2 instances
- [ ] Use Application Load Balancer for high availability

## Support

For issues or questions:

- Check the [AppFlowy documentation](https://docs.appflowy.io)
- Review Terraform and AWS documentation
- Open an issue in the repository
