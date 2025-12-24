# Get the AMI ID
locals {
  ami_id = var.ec2_ami_id != "" ? var.ec2_ami_id : data.aws_ami.amazon_linux[0].id
}

# EC2 Instance
resource "aws_instance" "appflowy" {
  ami           = local.ami_id
  instance_type = var.ec2_instance_type

  vpc_security_group_ids = [aws_security_group.ec2.id]
  iam_instance_profile   = aws_iam_instance_profile.ec2.name

  # Use key pair if provided
  key_name = var.ec2_key_pair_name != "" ? var.ec2_key_pair_name : null

  user_data = base64encode(templatefile("${path.module}/../docker/user-data.sh", {
    ssm_parameter_prefix = var.ssm_parameter_prefix
    aws_region           = var.aws_region
  }))

  root_block_device {
    volume_type = "gp3"
    volume_size = 30
    encrypted   = true
  }

  tags = {
    Name = "${var.project_name}-ec2"
  }
}

