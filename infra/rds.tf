resource "aws_db_subnet_group" "main" {
  name       = "trendo-db-subnet-group"
  subnet_ids = aws_subnet.private[*].id

  tags = {
    Name = "trendo-db-subnet-group"
  }
}

resource "aws_db_parameter_group" "postgres16" {
  name   = "trendo-postgres16"
  family = "postgres16"

  parameter {
    name  = "log_statement"
    value = "ddl"
  }

  parameter {
    name  = "log_min_duration_statement"
    value = "500"
  }

  tags = {
    Name = "trendo-postgres16"
  }
}

resource "aws_db_instance" "main" {
  identifier = "trendo-postgres"

  engine         = "postgres"
  engine_version = "16.10"
  instance_class = "db.t4g.micro"

  allocated_storage     = 20
  max_allocated_storage = 100
  storage_type          = "gp3"
  storage_encrypted     = true

  db_name  = "trendo"
  username = "trendo_app"

  manage_master_user_password = true

  db_subnet_group_name   = aws_db_subnet_group.main.name
  parameter_group_name   = aws_db_parameter_group.postgres16.name
  vpc_security_group_ids = [aws_security_group.rds.id]

  multi_az          = false
  publicly_accessible = false

  backup_retention_period = 7
  backup_window           = "03:00-04:00"
  maintenance_window      = "Mon:04:00-Mon:05:00"

  performance_insights_enabled = false
  monitoring_interval          = 0

  deletion_protection      = true
  skip_final_snapshot      = false
  final_snapshot_identifier = "trendo-postgres-final-snapshot"

  apply_immediately = false

  tags = {
    Name = "trendo-postgres"
  }
}

output "rds_endpoint" {
  value = aws_db_instance.main.endpoint
}

output "rds_secret_arn" {
  description = "Secrets Manager ARN holding the master user password (auto-managed by RDS)"
  value       = aws_db_instance.main.master_user_secret[0].secret_arn
}
