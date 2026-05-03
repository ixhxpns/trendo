resource "random_password" "mq_user" {
  length      = 32
  special     = false
  min_lower   = 4
  min_upper   = 4
  min_numeric = 4
}

resource "aws_mq_broker" "main" {
  broker_name = "trendo-mq"

  engine_type        = "RabbitMQ"
  engine_version     = "3.13"
  host_instance_type = "mq.m7g.medium"

  deployment_mode = "SINGLE_INSTANCE"

  subnet_ids         = [aws_subnet.private[0].id]
  security_groups    = [aws_security_group.mq.id]
  publicly_accessible = false

  user {
    username = "trendo_app"
    password = random_password.mq_user.result
  }

  encryption_options {
    use_aws_owned_key = true
  }

  auto_minor_version_upgrade = true
  apply_immediately          = false

  maintenance_window_start_time {
    day_of_week = "MONDAY"
    time_of_day = "04:00"
    time_zone   = "UTC"
  }

  tags = {
    Name = "trendo-mq"
  }
}

output "mq_endpoint" {
  value = aws_mq_broker.main.instances[0].endpoints[0]
}

output "mq_user_password" {
  value     = random_password.mq_user.result
  sensitive = true
}
