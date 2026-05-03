data "aws_iam_policy_document" "ecs_assume_role" {
  statement {
    effect  = "Allow"
    actions = ["sts:AssumeRole"]
    principals {
      type        = "Service"
      identifiers = ["ecs-tasks.amazonaws.com"]
    }
  }
}

resource "aws_iam_role" "ecs_task_execution" {
  name               = "trendo-ecs-task-execution"
  assume_role_policy = data.aws_iam_policy_document.ecs_assume_role.json

  tags = {
    Name = "trendo-ecs-task-execution"
  }
}

resource "aws_iam_role_policy_attachment" "ecs_task_execution_managed" {
  role       = aws_iam_role.ecs_task_execution.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AmazonECSTaskExecutionRolePolicy"
}

data "aws_iam_policy_document" "ecs_task_execution_secrets" {
  statement {
    effect = "Allow"
    actions = [
      "secretsmanager:GetSecretValue",
    ]
    resources = ["arn:aws:secretsmanager:${data.aws_region.current.name}:${data.aws_caller_identity.current.account_id}:secret:trendo/*"]
  }

  statement {
    effect = "Allow"
    actions = [
      "secretsmanager:GetSecretValue",
    ]
    resources = [aws_db_instance.main.master_user_secret[0].secret_arn]
  }
}

resource "aws_iam_role_policy" "ecs_task_execution_secrets" {
  name   = "trendo-ecs-task-execution-secrets"
  role   = aws_iam_role.ecs_task_execution.id
  policy = data.aws_iam_policy_document.ecs_task_execution_secrets.json
}

resource "aws_iam_role" "ecs_task_backend" {
  name               = "trendo-ecs-task-backend"
  assume_role_policy = data.aws_iam_policy_document.ecs_assume_role.json
  tags               = { Name = "trendo-ecs-task-backend" }
}

data "aws_iam_policy_document" "ecs_task_backend" {
  statement {
    sid    = "S3UploadsBucket"
    effect = "Allow"
    actions = [
      "s3:GetObject",
      "s3:PutObject",
      "s3:DeleteObject",
      "s3:PutObjectTagging",
      "s3:ListBucket",
    ]
    resources = [
      aws_s3_bucket.uploads.arn,
      "${aws_s3_bucket.uploads.arn}/*",
    ]
  }
}

resource "aws_iam_role_policy" "ecs_task_backend" {
  name   = "trendo-ecs-task-backend"
  role   = aws_iam_role.ecs_task_backend.id
  policy = data.aws_iam_policy_document.ecs_task_backend.json
}

resource "aws_iam_role" "ecs_task_ai" {
  name               = "trendo-ecs-task-ai"
  assume_role_policy = data.aws_iam_policy_document.ecs_assume_role.json
  tags               = { Name = "trendo-ecs-task-ai" }
}

data "aws_iam_policy_document" "ecs_task_ai" {
  statement {
    sid    = "S3UploadsBucketReadOnly"
    effect = "Allow"
    actions = [
      "s3:GetObject",
    ]
    resources = ["${aws_s3_bucket.uploads.arn}/*"]
  }
}

resource "aws_iam_role_policy" "ecs_task_ai" {
  name   = "trendo-ecs-task-ai"
  role   = aws_iam_role.ecs_task_ai.id
  policy = data.aws_iam_policy_document.ecs_task_ai.json
}

output "iam_task_execution_arn" {
  value = aws_iam_role.ecs_task_execution.arn
}

output "iam_task_backend_arn" {
  value = aws_iam_role.ecs_task_backend.arn
}

output "iam_task_ai_arn" {
  value = aws_iam_role.ecs_task_ai.arn
}
