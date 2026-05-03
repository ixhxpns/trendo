resource "aws_acm_certificate" "api" {
  domain_name       = "api.trendo.fashion"
  validation_method = "DNS"

  subject_alternative_names = ["trendo.fashion", "www.trendo.fashion"]

  lifecycle {
    create_before_destroy = true
  }

  tags = {
    Name = "trendo-api-cert"
  }
}

resource "aws_route53_record" "api_cert_validation" {
  for_each = {
    for dvo in aws_acm_certificate.api.domain_validation_options : dvo.domain_name => {
      name   = dvo.resource_record_name
      record = dvo.resource_record_value
      type   = dvo.resource_record_type
    }
  }

  allow_overwrite = true
  name            = each.value.name
  records         = [each.value.record]
  ttl             = 60
  type            = each.value.type
  zone_id         = aws_route53_zone.trendo.zone_id
}

output "acm_cert_arn" {
  value       = aws_acm_certificate.api.arn
  description = "ACM cert ARN. Will be PENDING_VALIDATION until GoDaddy NS is updated to delegate to Route53."
}
