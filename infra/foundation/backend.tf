terraform {
  backend "s3" {
    bucket       = "cp1-tfstate-963348789536"
    key          = "foundation/terraform.tfstate"
    region       = "us-east-2"
    encrypt      = true
    use_lockfile = true
  }
}
