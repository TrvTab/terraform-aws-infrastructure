# =========================================
# OUTPUTS.TF - Project 2: Terraform AWS Infrastructure
# =========================================
# This file defines all output values that will be displayed
# after successful Terraform deployment

# =========================================
# APPLICATION ACCESS
# =========================================

output "application_url" {
  description = "URL to access your Flask application through the Load Balancer"
  value       = "http://${aws_lb.main_alb.dns_name}"
}

output "alb_dns_name" {
  description = "DNS name of the Application Load Balancer"
  value       = aws_lb.main_alb.dns_name
}

output "health_check_url" {
  description = "Health check endpoint URL"
  value       = "http://${aws_lb.main_alb.dns_name}/health"
}

# =========================================
# NETWORK INFORMATION
# =========================================

output "vpc_id" {
  description = "ID of the VPC"
  value       = aws_vpc.main.id
}

output "vpc_cidr_block" {
  description = "CIDR block of the VPC"
  value       = aws_vpc.main.cidr_block
}

output "availability_zones" {
  description = "Availability zones where resources are deployed"
  value       = var.availability_zones
}

output "public_subnet_ids" {
  description = "IDs of public subnets (where ALB is deployed)"
  value       = aws_subnet.public[*].id
}

output "private_subnet_ids" {
  description = "IDs of private subnets (where EC2 instances run)"
  value       = aws_subnet.private[*].id
}

output "database_subnet_ids" {
  description = "IDs of database subnets (where RDS is deployed)"
  value       = aws_subnet.database[*].id
}

output "internet_gateway_id" {
  description = "ID of the Internet Gateway"
  value       = aws_internet_gateway.main.id
}

output "nat_gateway_ids" {
  description = "IDs of NAT Gateways"
  value       = aws_nat_gateway.private_nat[*].id
}

output "nat_gateway_public_ips" {
  description = "Public IP addresses assigned to NAT Gateways"
  value       = aws_eip.private_nat[*].public_ip
}

# =========================================
# COMPUTE RESOURCES
# =========================================

output "ec2_instance_id" {
  description = "ID of the EC2 instance running the Flask application"
  value       = aws_instance.ec2.id
}

output "ec2_private_ip" {
  description = "Private IP address of the EC2 instance"
  value       = aws_instance.ec2.private_ip
}

output "ec2_availability_zone" {
  description = "Availability zone where EC2 instance is running"
  value       = aws_instance.ec2.availability_zone
}

# =========================================
# DATABASE INFORMATION
# =========================================

output "rds_endpoint" {
  description = "RDS database endpoint (format: hostname:port)"
  value       = aws_db_instance.db_instance.endpoint
  sensitive   = true # Marked sensitive to hide from default output
}

output "rds_address" {
  description = "RDS database hostname (without port)"
  value       = aws_db_instance.db_instance.address
  sensitive   = true
}

output "rds_port" {
  description = "RDS database port"
  value       = aws_db_instance.db_instance.port
}

output "rds_database_name" {
  description = "Name of the database"
  value       = aws_db_instance.db_instance.db_name
}

output "rds_username" {
  description = "Master username for RDS"
  value       = aws_db_instance.db_instance.username
  sensitive   = true
}

output "rds_arn" {
  description = "ARN of the RDS instance"
  value       = aws_db_instance.db_instance.arn
}

# =========================================
# SECURITY GROUPS
# =========================================

output "security_group_ids" {
  description = "Map of security group IDs"
  value = {
    alb      = aws_security_group.alb.id
    web      = aws_security_group.web.id
    database = aws_security_group.database.id
  }
}

output "alb_security_group_id" {
  description = "Security group ID for Application Load Balancer"
  value       = aws_security_group.alb.id
}

output "web_security_group_id" {
  description = "Security group ID for web tier (EC2 instances)"
  value       = aws_security_group.web.id
}

output "database_security_group_id" {
  description = "Security group ID for database tier (RDS)"
  value       = aws_security_group.database.id
}

# =========================================
# MONITORING & LOGGING
# =========================================

output "cloudwatch_log_group_name" {
  description = "Name of CloudWatch log group for VPC Flow Logs"
  value       = aws_cloudwatch_log_group.flow_logs.name
}

output "cloudwatch_log_group_arn" {
  description = "ARN of CloudWatch log group"
  value       = aws_cloudwatch_log_group.flow_logs.arn
}

output "vpc_flow_log_id" {
  description = "ID of VPC Flow Log"
  value       = aws_flow_log.main.id
}

# =========================================
# LOAD BALANCER DETAILS
# =========================================

output "alb_arn" {
  description = "ARN of the Application Load Balancer"
  value       = aws_lb.main_alb.arn
}

output "alb_zone_id" {
  description = "Zone ID of the ALB (for Route53 alias records)"
  value       = aws_lb.main_alb.zone_id
}

output "target_group_arn" {
  description = "ARN of the ALB target group"
  value       = aws_lb_target_group.alb-target-group.arn
}

# =========================================
# CONFIGURATION SUMMARY
# =========================================

output "deployment_summary" {
  description = "Summary of deployed infrastructure"
  value = {
    region             = var.aws_region
    environment        = var.tag_environment
    vpc_cidr           = var.vpc_cidr
    nat_gateway_count  = var.nat_gateway_count
    ec2_instance_type  = var.ec2_instance_type
    rds_instance_class = aws_db_instance.db_instance.instance_class
    multi_az_enabled   = aws_db_instance.db_instance.multi_az
  }
}

# =========================================
# QUICK ACCESS COMMANDS
# =========================================

output "useful_commands" {
  description = "Useful commands for managing and testing your infrastructure"
  value       = <<-EOT
    
    ╔════════════════════════════════════════════════════════════════╗
    ║          PROJECT 2: TERRAFORM AWS INFRASTRUCTURE               ║
    ║                    DEPLOYMENT SUCCESSFUL                       ║
    ╚════════════════════════════════════════════════════════════════╝
    
    📌 APPLICATION ACCESS:
    ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
    • Application URL:  http://${aws_lb.main_alb.dns_name}
    • Health Check:     http://${aws_lb.main_alb.dns_name}/health
    • DB Test:          http://${aws_lb.main_alb.dns_name}/db-test
    
    📊 QUICK TESTS:
    ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
    # Test application health
    curl http://${aws_lb.main_alb.dns_name}/health
    
    # Test database connectivity
    curl http://${aws_lb.main_alb.dns_name}/db-test
    
    # View RDS endpoint (sensitive)
    terraform output rds_endpoint
    
    # View all outputs in JSON format
    terraform output -json
    
    🔍 MONITORING:
    ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
    # View VPC Flow Logs
    aws logs tail ${aws_cloudwatch_log_group.flow_logs.name} --follow
    
    # Check EC2 instance status
    aws ec2 describe-instances --instance-ids ${aws_instance.ec2.id}
    
    # View ALB target health
    aws elbv2 describe-target-health --target-group-arn ${aws_lb_target_group.alb-target-group.arn}
    
    🔐 SSH ACCESS (requires bastion or Systems Manager):
    ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
    # Connect via AWS Systems Manager Session Manager
    aws ssm start-session --target ${aws_instance.ec2.id}
    
    # Check application logs on EC2
    sudo journalctl -u webapp -f
    
    📝 RESOURCE IDS:
    ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
    • VPC ID:        ${aws_vpc.main.id}
    • EC2 ID:        ${aws_instance.ec2.id}
    • ALB ARN:       ${aws_lb.main_alb.arn}
    • RDS ARN:       ${aws_db_instance.db_instance.arn}
    
    🗑️  CLEANUP:
    ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
    # Destroy all infrastructure
    terraform destroy -auto-approve
    
    ⚠️  Note: ALB has deletion protection enabled in production!
    
  EOT
}

# =========================================
# CONNECTION STRING (for application config)
# =========================================

output "database_connection_string" {
  description = "Database connection string for application configuration (DO NOT LOG THIS)"
  value       = "postgresql://${aws_db_instance.db_instance.username}:${var.postgres_password}@${aws_db_instance.db_instance.endpoint}/${aws_db_instance.db_instance.db_name}"
  sensitive   = true
}

# =========================================
# TAGS INFORMATION
# =========================================

output "resource_tags" {
  description = "Tags applied to all resources"
  value = {
    Project     = var.tag_project
    Environment = var.tag_environment
    ManagedBy   = var.tag_managed_by
    Owner       = var.tag_owner
  }
}