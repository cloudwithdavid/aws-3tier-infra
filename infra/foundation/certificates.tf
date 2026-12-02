# Request a certificate from ACM
resource "aws_acm_certificate" "app" {
  domain_name       = aws_route53_zone.app.name
  validation_method = "DNS"

  lifecycle {
    create_before_destroy = true
  }
}

# Add the DNS record AWS requires to prove we control the domain
resource "aws_route53_record" "acm_validation" {
  zone_id = aws_route53_zone.app.zone_id
  name    = one(aws_acm_certificate.app.domain_validation_options).resource_record_name
  type    = "CNAME"
  ttl     = 60
  records = [one(aws_acm_certificate.app.domain_validation_options).resource_record_value]
}

# Fail the deployment if ACM doesn't validate the domain and issue the certificate
resource "aws_acm_certificate_validation" "app" {
  certificate_arn         = aws_acm_certificate.app.arn
  validation_record_fqdns = [aws_route53_record.acm_validation.fqdn]
}
