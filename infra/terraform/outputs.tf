output "ec2_instance_id" {
  description = "EC2 instance ID"
  value       = aws_instance.appflowy.id
}

output "ec2_instance_public_ip" {
  description = "EC2 instance public IP address"
  value       = aws_instance.appflowy.public_ip
}

output "ec2_instance_public_dns" {
  description = "EC2 instance public DNS name"
  value       = aws_instance.appflowy.public_dns
}

output "rds_endpoint" {
  description = "RDS instance endpoint"
  value       = aws_db_instance.appflowy.endpoint
}

output "rds_port" {
  description = "RDS instance port"
  value       = aws_db_instance.appflowy.port
}

output "rds_database_name" {
  description = "RDS database name"
  value       = aws_db_instance.appflowy.db_name
}

output "ssm_parameter_prefix" {
  description = "SSM Parameter Store prefix"
  value       = var.ssm_parameter_prefix
}

output "security_group_ec2_id" {
  description = "EC2 security group ID"
  value       = aws_security_group.ec2.id
}

output "security_group_rds_id" {
  description = "RDS security group ID"
  value       = aws_security_group.rds.id
}

output "ecr_repository_url" {
  description = "ECR repository URL for Docker images"
  value       = aws_ecr_repository.appflowy.repository_url
}

output "ecr_repository_name" {
  description = "ECR repository name"
  value       = aws_ecr_repository.appflowy.name
}

