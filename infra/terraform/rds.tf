# DB Subnet Group
resource "aws_db_subnet_group" "appflowy" {
  name       = "${var.project_name}-db-subnet-group"
  subnet_ids = data.aws_subnets.default.ids

  tags = {
    Name = "${var.project_name}-db-subnet-group"
  }
}

# Random password for RDS
resource "random_password" "rds_password" {
  length  = 16
  special = true
}

# RDS Parameter Group (optional - for custom PostgreSQL settings)
resource "aws_db_parameter_group" "appflowy" {
  name   = "${var.project_name}-postgres-${replace(var.rds_engine_version, ".", "")}"
  family = "postgres${split(".", var.rds_engine_version)[0]}"

  tags = {
    Name = "${var.project_name}-postgres-params"
  }
}

# RDS Instance
resource "aws_db_instance" "appflowy" {
  identifier = "${var.project_name}-db"

  engine         = "postgres"
  engine_version = var.rds_engine_version
  instance_class = var.rds_instance_class

  allocated_storage     = var.rds_allocated_storage
  max_allocated_storage = var.rds_max_allocated_storage

  db_name  = var.rds_database_name
  username = "appflowy_admin"
  password = random_password.rds_password.result

  db_subnet_group_name   = aws_db_subnet_group.appflowy.name
  vpc_security_group_ids = [aws_security_group.rds.id]
  parameter_group_name   = aws_db_parameter_group.appflowy.name

  backup_retention_period = var.rds_backup_retention_period
  backup_window           = var.rds_backup_window
  maintenance_window      = var.rds_maintenance_window

  skip_final_snapshot       = var.environment != "prod"
  final_snapshot_identifier = var.environment == "prod" ? "${var.project_name}-final-snapshot-${formatdate("YYYY-MM-DD-hhmm", timestamp())}" : null

  storage_encrypted = true
  deletion_protection = var.environment == "prod"

  enabled_cloudwatch_logs_exports = ["postgresql", "upgrade"]

  tags = {
    Name = "${var.project_name}-db"
  }
}

# Store RDS password in SSM (will be created in ssm_parameters.tf)
# The password is already generated here, so we'll reference it there

