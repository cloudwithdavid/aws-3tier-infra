# Establish the authoritative DNS zone for the application's subdomain.
resource "aws_route53_zone" "app" {
  name = "aws.cloudwithdavid.com"
}
