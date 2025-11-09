# Security Groups for ALB, Web App, and Database
resource "aws_security_group" "alb" {
  name        = "alb-sg"
  description = "security group for application load balancer"
  vpc_id      = aws_vpc.main.id
  tags = {
    Name = "${var.tag_project}-alb-sg"
  }
}

resource "aws_security_group" "web" {
  name        = "web-sg"
  description = "security group for ec2 web app"
  vpc_id      = aws_vpc.main.id
  tags = {
    Name = "${var.tag_project}-web-sg"
  }
}

resource "aws_security_group" "database" {
  name        = "database-sg"
  description = "security group for rds database"
  vpc_id      = aws_vpc.main.id
  tags = {
    Name = "${var.tag_project}-database-sg"
  }
}

# Ingress and Egress Rules
resource "aws_vpc_security_group_ingress_rule" "alb-from-http" {
  security_group_id = aws_security_group.alb.id
  cidr_ipv4         = "0.0.0.0/0"
  from_port         = 80
  ip_protocol       = "tcp"
  to_port           = 80
}


resource "aws_vpc_security_group_ingress_rule" "alb-from-https" {
  security_group_id = aws_security_group.alb.id
  cidr_ipv4         = "0.0.0.0/0"
  from_port         = 443
  ip_protocol       = "tcp"
  to_port           = 443
}


resource "aws_vpc_security_group_egress_rule" "alb-to-web" {
  security_group_id            = aws_security_group.alb.id
  referenced_security_group_id = aws_security_group.web.id
  from_port                    = 5000
  ip_protocol                  = "tcp"
  to_port                      = 5000
}


resource "aws_vpc_security_group_ingress_rule" "web-from-alb" {
  security_group_id            = aws_security_group.web.id
  referenced_security_group_id = aws_security_group.alb.id
  from_port                    = 5000
  ip_protocol                  = "tcp"
  to_port                      = 5000
}

resource "aws_vpc_security_group_egress_rule" "web-to-internet-http" {
  security_group_id = aws_security_group.web.id
  cidr_ipv4         = "0.0.0.0/0"
  from_port         = 80
  ip_protocol       = "tcp"
  to_port           = 80
}

resource "aws_vpc_security_group_ingress_rule" "web-from-vpc-ssh" {
  security_group_id = aws_security_group.web.id
  cidr_ipv4         = var.vpc_cidr
  from_port         = 22
  ip_protocol       = "tcp"
  to_port           = 22
}

resource "aws_vpc_security_group_egress_rule" "web-to-database" {
  security_group_id            = aws_security_group.web.id
  referenced_security_group_id = aws_security_group.database.id
  from_port                    = 5432
  ip_protocol                  = "tcp"
  to_port                      = 5432
}

resource "aws_vpc_security_group_ingress_rule" "database-from-web" {
  security_group_id            = aws_security_group.database.id
  referenced_security_group_id = aws_security_group.web.id
  from_port                    = 5432
  ip_protocol                  = "tcp"
  to_port                      = 5432
}