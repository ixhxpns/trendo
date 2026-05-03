resource "aws_route53_zone" "trendo" {
  name = "trendo.fashion"

  comment = "Trendo primary domain. Registered at GoDaddy, DNS delegated here."
}

output "trendo_nameservers" {
  description = "Update these at GoDaddy to delegate DNS to Route53"
  value       = aws_route53_zone.trendo.name_servers
}
