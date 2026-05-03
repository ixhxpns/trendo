resource "aws_security_group" "alb" {
  name        = "trendo-sg-alb"
  description = "Public ALB - accepts 80/443 from internet"
  vpc_id      = aws_vpc.main.id

  ingress {
    description = "HTTPS"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description = "HTTP (redirect to HTTPS)"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = { Name = "trendo-sg-alb" }
}

resource "aws_security_group" "ecs_backend" {
  name        = "trendo-sg-ecs-backend"
  description = "NestJS backend - accepts traffic from ALB only"
  vpc_id      = aws_vpc.main.id

  ingress {
    description     = "From ALB on backend port"
    from_port       = 3000
    to_port         = 3000
    protocol        = "tcp"
    security_groups = [aws_security_group.alb.id]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = { Name = "trendo-sg-ecs-backend" }
}

resource "aws_security_group" "ecs_ai" {
  name        = "trendo-sg-ecs-ai"
  description = "Python AI service - accepts traffic from backend only, no public ingress"
  vpc_id      = aws_vpc.main.id

  ingress {
    description     = "From backend on AI port"
    from_port       = 8000
    to_port         = 8000
    protocol        = "tcp"
    security_groups = [aws_security_group.ecs_backend.id]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = { Name = "trendo-sg-ecs-ai" }
}

resource "aws_security_group" "rds" {
  name        = "trendo-sg-rds"
  description = "Postgres - accepts from backend only"
  vpc_id      = aws_vpc.main.id

  ingress {
    description     = "Postgres from backend"
    from_port       = 5432
    to_port         = 5432
    protocol        = "tcp"
    security_groups = [aws_security_group.ecs_backend.id]
  }

  tags = { Name = "trendo-sg-rds" }
}

resource "aws_security_group" "redis" {
  name        = "trendo-sg-redis"
  description = "ElastiCache Redis - accepts from backend only"
  vpc_id      = aws_vpc.main.id

  ingress {
    description     = "Redis from backend"
    from_port       = 6379
    to_port         = 6379
    protocol        = "tcp"
    security_groups = [aws_security_group.ecs_backend.id]
  }

  tags = { Name = "trendo-sg-redis" }
}

resource "aws_security_group" "mq" {
  name        = "trendo-sg-mq"
  description = "Amazon MQ RabbitMQ - accepts from backend only"
  vpc_id      = aws_vpc.main.id

  ingress {
    description     = "AMQPS from backend"
    from_port       = 5671
    to_port         = 5671
    protocol        = "tcp"
    security_groups = [aws_security_group.ecs_backend.id]
  }

  tags = { Name = "trendo-sg-mq" }
}
