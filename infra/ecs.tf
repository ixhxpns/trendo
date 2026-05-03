resource "aws_ecs_cluster" "main" {
  name = "trendo-cluster"

  setting {
    name  = "containerInsights"
    value = "disabled"
  }

  tags = {
    Name = "trendo-cluster"
  }
}

resource "aws_ecs_cluster_capacity_providers" "main" {
  cluster_name       = aws_ecs_cluster.main.name
  capacity_providers = ["FARGATE", "FARGATE_SPOT"]

  default_capacity_provider_strategy {
    capacity_provider = "FARGATE"
    weight            = 1
    base              = 1
  }
}

locals {
  backend_secret_keys = [
    "NODE_ENV", "APP_NAME", "APP_PORT", "APP_HOST", "APP_FRONT",
    "DB_HOST", "DB_PORT", "DB_DATABASE", "DB_SSL", "ENABLE_ORM_LOGS",
    "JWT_SECRET", "JWT_EXPIRES_IN", "JWT_REFRESH_EXPIRES_IN",
    "REDIS_HOST", "REDIS_PORT", "REDIS_PASSWORD", "REDIS_TLS", "REDIS_PREFIX",
    "AMQP_HOST", "AMQP_PORT", "AMQP_USER", "AMQP_PASS", "AMQP_VHOST", "AMQP_SECURE",
    "S3_REGION", "S3_BUCKET", "S3_ENDPOINT", "S3_ACCESS_KEY_ID", "S3_SECRET_ACCESS_KEY",
    "AI_RECOMMENDATION_URL", "AI_RECOGNITION_URL", "AI_STYLIST_URL", "AI_INSPIRATION_URL", "AI_PORTRET_MODEL",
    "GOOGLE_CLIENT_ID", "GOOGLE_CLIENT_SECRET", "GOOGLE_CALLBACK_URL",
    "GOOGLE_SERVICE_ACCOUNT_EMAIL", "GOOGLE_SERVICE_ACCOUNT_PRIVATE_KEY",
    "APPLE_CLIENT_ID", "APPLE_TEAM_ID", "APPLE_KEY_ID", "APPLE_PRIVATE_KEY",
    "APPLE_PROD_URL", "APPLE_SANDBOX_URL", "APPLE_SPECIFIC_SHARED_SECRET",
    "SMTP_HOST", "SMTP_PORT", "SMTP_SECURE", "SMTP_USER", "SMTP_PASS", "SMTP_FROM",
    "BIGDATACLOUD_API_KEY", "BIGDATACLOUD_ENDPOINT",
    "WEATHERAPI_API_KEY", "WEATHERAPI_ENDPOINT",
    "SHOPPING_API_KEY", "SHOPPING_API_ENDPOINT",
  ]

  ai_secret_keys = [
    "OPENAI_KEY", "GEMINI_API_KEY", "FAL_KEY",
    "BETTERSTACK_SOURCE_TOKEN", "BETTERSTACK_HOST", "LOG_LEVEL",
  ]

  backend_app_secrets = [
    for key in local.backend_secret_keys : {
      name      = key
      valueFrom = "${aws_secretsmanager_secret.backend.arn}:${key}::"
    }
  ]

  backend_db_secrets = [
    {
      name      = "DB_USERNAME"
      valueFrom = "${aws_db_instance.main.master_user_secret[0].secret_arn}:username::"
    },
    {
      name      = "DB_PASSWORD"
      valueFrom = "${aws_db_instance.main.master_user_secret[0].secret_arn}:password::"
    },
  ]

  ai_secrets = [
    for key in local.ai_secret_keys : {
      name      = key
      valueFrom = "${aws_secretsmanager_secret.ai.arn}:${key}::"
    }
  ]
}

resource "aws_ecs_task_definition" "backend" {
  family                   = "trendo-backend"
  cpu                      = 512
  memory                   = 1024
  network_mode             = "awsvpc"
  requires_compatibilities = ["FARGATE"]

  execution_role_arn = aws_iam_role.ecs_task_execution.arn
  task_role_arn      = aws_iam_role.ecs_task_backend.arn

  runtime_platform {
    operating_system_family = "LINUX"
    cpu_architecture        = "ARM64"
  }

  container_definitions = jsonencode([{
    name      = "backend"
    image     = "${aws_ecr_repository.backend.repository_url}:latest"
    essential = true

    portMappings = [{
      containerPort = 3000
      protocol      = "tcp"
    }]

    secrets = concat(local.backend_app_secrets, local.backend_db_secrets)

    logConfiguration = {
      logDriver = "awslogs"
      options = {
        awslogs-group         = aws_cloudwatch_log_group.backend.name
        awslogs-region        = data.aws_region.current.name
        awslogs-stream-prefix = "backend"
      }
    }
  }])

  tags = {
    Name = "trendo-backend-task"
  }
}

resource "aws_ecs_task_definition" "ai" {
  family                   = "trendo-ai"
  cpu                      = 1024
  memory                   = 2048
  network_mode             = "awsvpc"
  requires_compatibilities = ["FARGATE"]

  execution_role_arn = aws_iam_role.ecs_task_execution.arn
  task_role_arn      = aws_iam_role.ecs_task_ai.arn

  runtime_platform {
    operating_system_family = "LINUX"
    cpu_architecture        = "ARM64"
  }

  container_definitions = jsonencode([{
    name      = "ai"
    image     = "${aws_ecr_repository.ai.repository_url}:latest"
    essential = true

    portMappings = [{
      containerPort = 8000
      protocol      = "tcp"
    }]

    secrets = local.ai_secrets

    logConfiguration = {
      logDriver = "awslogs"
      options = {
        awslogs-group         = aws_cloudwatch_log_group.ai.name
        awslogs-region        = data.aws_region.current.name
        awslogs-stream-prefix = "ai"
      }
    }
  }])

  tags = {
    Name = "trendo-ai-task"
  }
}

resource "aws_ecs_service" "backend" {
  name            = "trendo-backend"
  cluster         = aws_ecs_cluster.main.id
  task_definition = aws_ecs_task_definition.backend.arn
  desired_count   = 0
  launch_type     = "FARGATE"

  network_configuration {
    subnets          = aws_subnet.private[*].id
    security_groups  = [aws_security_group.ecs_backend.id]
    assign_public_ip = false
  }

  load_balancer {
    target_group_arn = aws_lb_target_group.backend.arn
    container_name   = "backend"
    container_port   = 3000
  }

  deployment_minimum_healthy_percent = 50
  deployment_maximum_percent         = 200

  enable_execute_command = true

  lifecycle {
    ignore_changes = [desired_count, task_definition]
  }

  depends_on = [aws_lb_listener.http]

  tags = {
    Name = "trendo-backend-service"
  }
}

resource "aws_ecs_service" "ai" {
  name            = "trendo-ai"
  cluster         = aws_ecs_cluster.main.id
  task_definition = aws_ecs_task_definition.ai.arn
  desired_count   = 0

  capacity_provider_strategy {
    capacity_provider = "FARGATE_SPOT"
    weight            = 1
  }

  network_configuration {
    subnets          = aws_subnet.private[*].id
    security_groups  = [aws_security_group.ecs_ai.id]
    assign_public_ip = false
  }

  service_registries {
    registry_arn = aws_service_discovery_service.ai.arn
  }

  deployment_minimum_healthy_percent = 50
  deployment_maximum_percent         = 200

  enable_execute_command = true

  lifecycle {
    ignore_changes = [desired_count, task_definition]
  }

  tags = {
    Name = "trendo-ai-service"
  }
}

resource "aws_appautoscaling_target" "backend" {
  service_namespace  = "ecs"
  resource_id        = "service/${aws_ecs_cluster.main.name}/${aws_ecs_service.backend.name}"
  scalable_dimension = "ecs:service:DesiredCount"
  min_capacity       = 1
  max_capacity       = 3
}

resource "aws_appautoscaling_policy" "backend_cpu" {
  name               = "trendo-backend-cpu70"
  service_namespace  = aws_appautoscaling_target.backend.service_namespace
  resource_id        = aws_appautoscaling_target.backend.resource_id
  scalable_dimension = aws_appautoscaling_target.backend.scalable_dimension
  policy_type        = "TargetTrackingScaling"

  target_tracking_scaling_policy_configuration {
    predefined_metric_specification {
      predefined_metric_type = "ECSServiceAverageCPUUtilization"
    }
    target_value       = 70
    scale_in_cooldown  = 300
    scale_out_cooldown = 60
  }
}

resource "aws_appautoscaling_target" "ai" {
  service_namespace  = "ecs"
  resource_id        = "service/${aws_ecs_cluster.main.name}/${aws_ecs_service.ai.name}"
  scalable_dimension = "ecs:service:DesiredCount"
  min_capacity       = 1
  max_capacity       = 2
}

resource "aws_appautoscaling_policy" "ai_cpu" {
  name               = "trendo-ai-cpu60"
  service_namespace  = aws_appautoscaling_target.ai.service_namespace
  resource_id        = aws_appautoscaling_target.ai.resource_id
  scalable_dimension = aws_appautoscaling_target.ai.scalable_dimension
  policy_type        = "TargetTrackingScaling"

  target_tracking_scaling_policy_configuration {
    predefined_metric_specification {
      predefined_metric_type = "ECSServiceAverageCPUUtilization"
    }
    target_value       = 60
    scale_in_cooldown  = 300
    scale_out_cooldown = 60
  }
}

output "ecs_cluster_name" {
  value = aws_ecs_cluster.main.name
}
