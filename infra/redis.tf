resource "aws_elasticache_subnet_group" "main" {
  name       = "trendo-redis-subnet-group"
  subnet_ids = aws_subnet.private[*].id

  tags = {
    Name = "trendo-redis-subnet-group"
  }
}

resource "random_password" "redis_auth" {
  length      = 32
  special     = false
  min_lower   = 4
  min_upper   = 4
  min_numeric = 4
}

resource "aws_elasticache_replication_group" "main" {
  replication_group_id = "trendo-redis"
  description          = "Trendo Redis cache and session store"

  engine               = "redis"
  engine_version       = "7.1"
  node_type            = "cache.t4g.micro"
  num_cache_clusters   = 1
  port                 = 6379
  parameter_group_name = "default.redis7"

  subnet_group_name  = aws_elasticache_subnet_group.main.name
  security_group_ids = [aws_security_group.redis.id]

  transit_encryption_enabled = true
  at_rest_encryption_enabled = true
  auth_token                 = random_password.redis_auth.result

  automatic_failover_enabled = false
  multi_az_enabled           = false

  snapshot_retention_limit = 1
  snapshot_window          = "02:00-03:00"
  maintenance_window       = "mon:03:00-mon:04:00"

  apply_immediately = false

  tags = {
    Name = "trendo-redis"
  }
}

output "redis_primary_endpoint" {
  value = aws_elasticache_replication_group.main.primary_endpoint_address
}

output "redis_auth_token" {
  value     = random_password.redis_auth.result
  sensitive = true
}
