resource "aws_db_subnet_group" "main" {
  name       = lower("${var.tag_project}-db-subnet-group")
  subnet_ids = aws_subnet.database[*].id
  tags       = { Name = "${var.tag_project}-db-subnet-group" }
}

resource "aws_db_instance" "db_instance" {
  allocated_storage               = 20
  db_name                         = "mydb"
  storage_type                    = "gp3"
  storage_encrypted               = true
  engine                          = "postgres"
  engine_version                  = "17"
  instance_class                  = "db.t3.micro"
  username                        = var.postgres_username
  password                        = var.postgres_password
  skip_final_snapshot             = var.is_in_development_environment
  db_subnet_group_name            = aws_db_subnet_group.main.name
  vpc_security_group_ids          = [aws_security_group.database.id]
  publicly_accessible             = false
  backup_retention_period         = var.is_in_development_environment ? 1 : 7
  backup_window                   = "03:00-04:00"
  maintenance_window              = "Mon:04:00-Mon:05:00"
  multi_az                        = !var.is_in_development_environment
  enabled_cloudwatch_logs_exports = ["postgresql", "upgrade"]
  deletion_protection             = !var.is_in_development_environment
  auto_minor_version_upgrade      = var.is_in_development_environment
  tags = {
    Name = "${var.tag_project}-rds"
  }
}