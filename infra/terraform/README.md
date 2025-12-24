# Terraform Infrastructure

This directory contains Terraform configuration files for deploying AppFlowy infrastructure on AWS.

## Quick Start

1. Copy the example variables file:

   ```bash
   cp terraform.tfvars.example terraform.tfvars
   ```

2. Edit `terraform.tfvars` with your values

3. Initialize Terraform:

   ```bash
   terraform init
   ```

4. Review the plan:

   ```bash
   terraform plan
   ```

5. Apply (if everything looks good):
   ```bash
   terraform apply
   ```

## File Structure

- `main.tf` - Provider configuration and backend settings
- `variables.tf` - Input variables
- `outputs.tf` - Output values
- `data.tf` - Data sources (VPC, AMI, etc.)
- `ec2.tf` - EC2 instance configuration
- `rds.tf` - RDS PostgreSQL configuration
- `security_groups.tf` - Security group rules
- `iam.tf` - IAM roles and policies
- `ssm_parameters.tf` - SSM Parameter Store resources
- `terraform.tfvars.example` - Example variables file

## GitHub Actions Integration

This infrastructure can be deployed via GitHub Actions. See the main [README.md](../README.md) for details.

## State Management

By default, Terraform state is stored locally. For production use, configure remote state:

1. Uncomment the `backend "s3"` block in `main.tf`
2. Create an S3 bucket for state storage
3. Optionally enable versioning and encryption on the bucket

## Security Notes

- Never commit `terraform.tfvars` with sensitive values
- Use SSM Parameter Store for secrets (automatically configured)
- Review security group rules before applying
- Enable deletion protection for production RDS instances
