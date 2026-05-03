resource "aws_cloudwatch_log_group" "backend" {
  name              = "/ecs/trendo-backend"
  retention_in_days = 7

  tags = {
    Name = "trendo-backend-logs"
  }
}

resource "aws_cloudwatch_log_group" "ai" {
  name              = "/ecs/trendo-ai"
  retention_in_days = 7

  tags = {
    Name = "trendo-ai-logs"
  }
}
