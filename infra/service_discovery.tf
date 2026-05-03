resource "aws_service_discovery_private_dns_namespace" "trendo" {
  name        = "trendo.local"
  description = "Internal DNS for service-to-service calls (backend -> ai)"
  vpc         = aws_vpc.main.id

  tags = {
    Name = "trendo.local"
  }
}

resource "aws_service_discovery_service" "ai" {
  name = "ai"

  dns_config {
    namespace_id = aws_service_discovery_private_dns_namespace.trendo.id

    dns_records {
      ttl  = 10
      type = "A"
    }

    routing_policy = "MULTIVALUE"
  }

  health_check_custom_config {
    failure_threshold = 1
  }

  tags = {
    Name = "trendo-sd-ai"
  }
}

output "ai_internal_dns" {
  value       = "ai.${aws_service_discovery_private_dns_namespace.trendo.name}"
  description = "Backend uses this hostname to reach the AI service: ai.trendo.local:8000"
}
