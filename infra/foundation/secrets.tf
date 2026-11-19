# Initialize an empty secret in Secrets Manager to store the app's database credentials
resource "aws_secretsmanager_secret" "app_db" {
  name = "cp1/app/db-credentials"
}

# Generate an ephemeral database password
ephemeral "random_password" "app_db" {
  length  = 32
  special = false
}

# Store the app's database credentials. Keep the password ephemeral in Terraform.
resource "aws_secretsmanager_secret_version" "app_db" {
  secret_id = aws_secretsmanager_secret.app_db.id

  secret_string_wo = jsonencode({
    username = "app_user"
    password = ephemeral.random_password.app_db.result
  })

  secret_string_wo_version = 1
}
