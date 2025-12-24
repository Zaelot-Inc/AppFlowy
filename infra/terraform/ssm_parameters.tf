# Database configuration parameters
resource "aws_ssm_parameter" "database_host" {
  name  = "${var.ssm_parameter_prefix}/database/host"
  type  = "String"
  value = aws_db_instance.appflowy.endpoint

  tags = {
    Name = "${var.project_name}-db-host"
  }
}

resource "aws_ssm_parameter" "database_port" {
  name  = "${var.ssm_parameter_prefix}/database/port"
  type  = "String"
  value = tostring(aws_db_instance.appflowy.port)

  tags = {
    Name = "${var.project_name}-db-port"
  }
}

resource "aws_ssm_parameter" "database_name" {
  name  = "${var.ssm_parameter_prefix}/database/name"
  type  = "String"
  value = aws_db_instance.appflowy.db_name

  tags = {
    Name = "${var.project_name}-db-name"
  }
}

resource "aws_ssm_parameter" "database_username" {
  name  = "${var.ssm_parameter_prefix}/database/username"
  type  = "String"
  value = aws_db_instance.appflowy.username

  tags = {
    Name = "${var.project_name}-db-username"
  }
}

resource "aws_ssm_parameter" "database_password" {
  name  = "${var.ssm_parameter_prefix}/database/password"
  type  = "SecureString"
  value = random_password.rds_password.result

  tags = {
    Name = "${var.project_name}-db-password"
  }
}

# AppFlowy Cloud configuration (optional)
resource "aws_ssm_parameter" "appflowy_cloud_url" {
  count = var.appflowy_cloud_url != "" ? 1 : 0
  name  = "${var.ssm_parameter_prefix}/app/cloud_url"
  type  = "String"
  value = var.appflowy_cloud_url

  tags = {
    Name = "${var.project_name}-cloud-url"
  }
}

resource "aws_ssm_parameter" "appflowy_ws_url" {
  count = var.appflowy_ws_url != "" ? 1 : 0
  name  = "${var.ssm_parameter_prefix}/app/ws_url"
  type  = "String"
  value = var.appflowy_ws_url

  tags = {
    Name = "${var.project_name}-ws-url"
  }
}

resource "aws_ssm_parameter" "appflowy_gotrue_url" {
  count = var.appflowy_gotrue_url != "" ? 1 : 0
  name  = "${var.ssm_parameter_prefix}/app/gotrue_url"
  type  = "String"
  value = var.appflowy_gotrue_url

  tags = {
    Name = "${var.project_name}-gotrue-url"
  }
}

# AWS credentials (if using DynamoDB)
resource "aws_ssm_parameter" "aws_access_key_id" {
  count = var.aws_access_key_id != "" ? 1 : 0
  name  = "${var.ssm_parameter_prefix}/aws/access_key_id"
  type  = "SecureString"
  value = var.aws_access_key_id

  tags = {
    Name = "${var.project_name}-aws-access-key"
  }
}

resource "aws_ssm_parameter" "aws_secret_access_key" {
  count = var.aws_secret_access_key != "" ? 1 : 0
  name  = "${var.ssm_parameter_prefix}/aws/secret_access_key"
  type  = "SecureString"
  value = var.aws_secret_access_key

  tags = {
    Name = "${var.project_name}-aws-secret-key"
  }
}

resource "aws_ssm_parameter" "aws_region" {
  name  = "${var.ssm_parameter_prefix}/aws/region"
  type  = "String"
  value = var.aws_region

  tags = {
    Name = "${var.project_name}-aws-region"
  }
}

# Sentry DSN (optional)
resource "aws_ssm_parameter" "sentry_dsn" {
  count = var.sentry_dsn != "" ? 1 : 0
  name  = "${var.ssm_parameter_prefix}/app/sentry_dsn"
  type  = "SecureString"
  value = var.sentry_dsn

  tags = {
    Name = "${var.project_name}-sentry-dsn"
  }
}

