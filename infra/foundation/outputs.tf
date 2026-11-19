output "hosted_zone_id" {
  value = aws_route53_zone.app.zone_id
}

output "name_servers" {
  value = aws_route53_zone.app.name_servers
}

output "certificate_arn" {
  value = aws_acm_certificate_validation.app.certificate_arn
}

output "app_db_secret_arn" {
  value = aws_secretsmanager_secret.app_db.arn
}
