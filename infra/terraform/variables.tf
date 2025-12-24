variable "aws_region" {
  description = "AWS region for resources"
  type        = string
  default     = "us-east-1"
}

variable "environment" {
  description = "Environment name (e.g., dev, staging, prod)"
  type        = string
  default     = "dev"
}

variable "project_name" {
  description = "Project name for resource naming"
  type        = string
  default     = "appflowy"
}

# EC2 Variables
variable "ec2_instance_type" {
  description = "EC2 instance type"
  type        = string
  default     = "t3.medium"
}

variable "ec2_key_pair_name" {
  description = "Name of the AWS Key Pair for EC2 SSH access"
  type        = string
  default     = ""
}

variable "ec2_ami_id" {
  description = "AMI ID for EC2 instance. If not provided, will use latest Amazon Linux 2023"
  type        = string
  default     = ""
}

# RDS Variables
variable "rds_instance_class" {
  description = "RDS instance class"
  type        = string
  default     = "db.t3.micro"
}

variable "rds_engine_version" {
  description = "PostgreSQL engine version"
  type        = string
  default     = "15.4"
}

variable "rds_allocated_storage" {
  description = "RDS allocated storage in GB"
  type        = number
  default     = 20
}

variable "rds_max_allocated_storage" {
  description = "RDS maximum allocated storage in GB for autoscaling"
  type        = number
  default     = 100
}

variable "rds_database_name" {
  description = "Name of the default database to create"
  type        = string
  default     = "appflowy"
}

variable "rds_backup_retention_period" {
  description = "Number of days to retain backups"
  type        = number
  default     = 7
}

variable "rds_backup_window" {
  description = "Preferred backup window"
  type        = string
  default     = "03:00-04:00"
}

variable "rds_maintenance_window" {
  description = "Preferred maintenance window"
  type        = string
  default     = "mon:04:00-mon:05:00"
}

# Security Group Variables
variable "allowed_cidr_blocks" {
  description = "CIDR blocks allowed to access EC2 instance"
  type        = list(string)
  default     = ["0.0.0.0/0"] # Restrict this in production
}

variable "allowed_ssh_cidr_blocks" {
  description = "CIDR blocks allowed to SSH to EC2 instance"
  type        = list(string)
  default     = ["0.0.0.0/0"] # Restrict this in production
}

# SSM Parameter Variables
variable "ssm_parameter_prefix" {
  description = "Prefix for SSM Parameter Store paths"
  type        = string
  default     = "/appflowy"
}

# AppFlowy Configuration Variables
variable "appflowy_cloud_url" {
  description = "AppFlowy Cloud base URL (if using cloud mode)"
  type        = string
  default     = ""
}

variable "appflowy_ws_url" {
  description = "AppFlowy WebSocket URL (if using cloud mode)"
  type        = string
  default     = ""
}

variable "appflowy_gotrue_url" {
  description = "GoTrue URL (if using cloud mode)"
  type        = string
  default     = ""
}

variable "aws_access_key_id" {
  description = "AWS Access Key ID (if using DynamoDB)"
  type        = string
  default     = ""
  sensitive   = true
}

variable "aws_secret_access_key" {
  description = "AWS Secret Access Key (if using DynamoDB)"
  type        = string
  default     = ""
  sensitive   = true
}

variable "sentry_dsn" {
  description = "Sentry DSN for error tracking"
  type        = string
  default     = ""
  sensitive   = true
}

