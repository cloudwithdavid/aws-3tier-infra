output "hosted_zone_id" {
  value = aws_route53_zone.app.zone_id
}

output "name_servers" {
  value = aws_route53_zone.app.name_servers
}
