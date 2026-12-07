resource "aws_cloudwatch_log_group" "vpc_flow_logs" {
  name              = "/cp1/vpc/flow-logs"
  log_group_class   = "STANDARD"
  retention_in_days = 7
  skip_destroy      = false
}
