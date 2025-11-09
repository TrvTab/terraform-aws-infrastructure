variable "aws_region" {
  type    = string
  default = "us-east-1"
}

variable "vpc_cidr" {
  type    = string
  default = "10.0.0.0/16"
}

variable "tag_project" {
  type    = string
  default = "Terraform-AWS-Project-2"
}

variable "tag_environment" {
  type    = string
  default = "development"
}

variable "tag_managed_by" {
  type    = string
  default = "Terraform"
}

variable "tag_owner" {
  type = string
}

variable "availability_zones" {
  type = list(string)
}

variable "nat_gateway_count" {
  description = "Number of NAT Gateways (1 for dev to save money but would be 2 for production)"
  type        = number
  default     = 1
}


variable "log_retention_in_days" {
  description = "Retention period for CloudWatch Log Group in days. 7 for dev, 30 for production."
  type        = number
  default     = 7
}

variable "ec2_instance_type" {
  description = "EC2 Instance Type"
  type        = string
  default     = "t3.micro"
}

variable "ec2_key_name" {
  type        = string
  description = "EC2 key pair name for SSH access"
}

variable "postgres_username" {
  type        = string
  description = "Username postgres"
}
variable "postgres_password" {
  type        = string
  description = "Password postgres"
  sensitive   = true
}

variable "flask_app_port" {
  description = "Port the Flask application listens on"
  type        = number
  default     = 5000
}

variable "db_name" {
  description = "Database name for the web application"
  type        = string
  default     = "webapp_db"
}

variable "is_in_development_environment" {
  description = "Boolean to indicate if the environment is development or production"
  type        = bool
  default     = true
}