resource "random_password" "jwt_secret" {
  length  = 64
  special = false
}

locals {
  mq_host = replace(replace(aws_mq_broker.main.instances[0].endpoints[0], "amqps://", ""), ":5671", "")

  ai_base = "http://${aws_service_discovery_private_dns_namespace.trendo.name}:8000"
}

resource "aws_secretsmanager_secret" "backend" {
  name                    = "trendo/backend"
  description             = "Trendo NestJS backend - all env vars (sensitive + config)"
  recovery_window_in_days = 0

  tags = {
    Name = "trendo-backend-secret"
  }
}

resource "aws_secretsmanager_secret_version" "backend" {
  secret_id = aws_secretsmanager_secret.backend.id
  secret_string = jsonencode({
    NODE_ENV  = "production"
    APP_NAME  = "Trendo"
    APP_PORT  = "3000"
    APP_HOST  = "https://api.trendo.fashion"
    APP_FRONT = "https://trendo.fashion"

    DB_HOST           = split(":", aws_db_instance.main.endpoint)[0]
    DB_PORT           = "5432"
    DB_DATABASE       = "trendo"
    DB_SSL            = "true"
    ENABLE_ORM_LOGS   = "false"

    JWT_SECRET             = random_password.jwt_secret.result
    JWT_EXPIRES_IN         = "15m"
    JWT_REFRESH_EXPIRES_IN = "30d"

    REDIS_HOST     = aws_elasticache_replication_group.main.primary_endpoint_address
    REDIS_PORT     = "6379"
    REDIS_PASSWORD = random_password.redis_auth.result
    REDIS_TLS      = "true"
    REDIS_PREFIX   = "trendo:prod:"

    AMQP_HOST   = local.mq_host
    AMQP_PORT   = "5671"
    AMQP_USER   = "trendo_app"
    AMQP_PASS   = random_password.mq_user.result
    AMQP_VHOST  = "/"
    AMQP_SECURE = "true"

    S3_REGION              = data.aws_region.current.name
    S3_BUCKET              = aws_s3_bucket.uploads.id
    S3_ENDPOINT            = "https://${aws_s3_bucket.uploads.bucket_regional_domain_name}/"
    S3_ACCESS_KEY_ID       = "REPLACE-ME-IF-NOT-USING-IAM-TASK-ROLE"
    S3_SECRET_ACCESS_KEY   = "REPLACE-ME-IF-NOT-USING-IAM-TASK-ROLE"

    AI_RECOMMENDATION_URL = "${local.ai_base}/recommendations/v3"
    AI_RECOGNITION_URL    = "${local.ai_base}/clothes_recognition"
    AI_STYLIST_URL        = "${local.ai_base}/ai_stylist_quick_insights"
    AI_INSPIRATION_URL    = "${local.ai_base}/inspiration"
    AI_PORTRET_MODEL      = "${local.ai_base}/models/portrait"

    GOOGLE_CLIENT_ID                     = "REPLACE-ME"
    GOOGLE_CLIENT_SECRET                 = "REPLACE-ME"
    GOOGLE_CALLBACK_URL                  = "https://api.trendo.fashion/auth/google/callback"
    GOOGLE_SERVICE_ACCOUNT_EMAIL         = "REPLACE-ME"
    GOOGLE_SERVICE_ACCOUNT_PRIVATE_KEY   = "REPLACE-ME"

    APPLE_CLIENT_ID  = "com.trendo.trendoapp"
    APPLE_TEAM_ID    = "REPLACE-ME"
    APPLE_KEY_ID     = "REPLACE-ME"
    APPLE_PRIVATE_KEY = "REPLACE-ME"

    APPLE_PROD_URL                 = "https://buy.itunes.apple.com/verifyReceipt"
    APPLE_SANDBOX_URL              = "https://sandbox.itunes.apple.com/verifyReceipt"
    APPLE_SPECIFIC_SHARED_SECRET   = "REPLACE-ME"

    SMTP_HOST   = "email-smtp.eu-west-1.amazonaws.com"
    SMTP_PORT   = "587"
    SMTP_SECURE = "false"
    SMTP_USER   = "REPLACE-ME"
    SMTP_PASS   = "REPLACE-ME"
    SMTP_FROM   = "Trendo <noreply@trendo.fashion>"

    BIGDATACLOUD_API_KEY  = "REPLACE-ME"
    BIGDATACLOUD_ENDPOINT = "https://api.bigdatacloud.net/"
    WEATHERAPI_API_KEY    = "REPLACE-ME"
    WEATHERAPI_ENDPOINT   = "https://api.weatherapi.com/v1/"
    SHOPPING_API_KEY      = "REPLACE-ME"
    SHOPPING_API_ENDPOINT = "REPLACE-ME"
  })

  lifecycle {
    ignore_changes = [secret_string]
  }
}

resource "aws_secretsmanager_secret" "ai" {
  name                    = "trendo/ai"
  description             = "Trendo Python AI service - API keys"
  recovery_window_in_days = 0

  tags = {
    Name = "trendo-ai-secret"
  }
}

resource "aws_secretsmanager_secret_version" "ai" {
  secret_id = aws_secretsmanager_secret.ai.id
  secret_string = jsonencode({
    OPENAI_KEY               = "REPLACE-ME"
    GEMINI_API_KEY           = "REPLACE-ME"
    FAL_KEY                  = "REPLACE-ME"
    BETTERSTACK_SOURCE_TOKEN = "REPLACE-ME"
    BETTERSTACK_HOST         = "REPLACE-ME"
    LOG_LEVEL                = "INFO"
  })

  lifecycle {
    ignore_changes = [secret_string]
  }
}

output "secret_backend_arn" {
  value = aws_secretsmanager_secret.backend.arn
}

output "secret_ai_arn" {
  value = aws_secretsmanager_secret.ai.arn
}
