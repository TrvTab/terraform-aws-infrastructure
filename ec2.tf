data "aws_ami" "ubuntu" {
  most_recent = true

  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd/ubuntu-jammy-22.04-amd64-server-*"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }

  owners = ["099720109477"] # Canonical
}

resource "aws_instance" "ec2" {
  ami             = data.aws_ami.ubuntu.id
  instance_type   = var.ec2_instance_type
  subnet_id       = aws_subnet.private[0].id
  security_groups = [aws_security_group.web.id]
  key_name        = var.ec2_key_name
  monitoring      = true
  metadata_options {
    http_tokens                 = "required"
    http_endpoint               = "enabled"
    http_put_response_hop_limit = 1 # prevent metadata from being forwarded / accessed by others but itself
  }
  root_block_device {
    volume_type           = "gp3"
    volume_size           = 8
    encrypted             = true
    delete_on_termination = true
  }
  tags = {
    Name        = "${var.tag_project}-ec2-instance"
    Project     = var.tag_project
    Environment = var.tag_environment
    ManagedBy   = var.tag_managed_by
    Owner       = var.tag_owner
  }
}