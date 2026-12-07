locals {
  subnets = {
    public-a = {
      availability_zone = "us-east-2a"
      cidr_block        = "10.0.1.0/24"
      tier              = "public"
    }
    public-b = {
      availability_zone = "us-east-2b"
      cidr_block        = "10.0.2.0/24"
      tier              = "public"
    }
    application-a = {
      availability_zone = "us-east-2a"
      cidr_block        = "10.0.11.0/24"
      tier              = "application"
    }
    application-b = {
      availability_zone = "us-east-2b"
      cidr_block        = "10.0.12.0/24"
      tier              = "application"
    }
    database-a = {
      availability_zone = "us-east-2a"
      cidr_block        = "10.0.21.0/24"
      tier              = "database"
    }
    database-b = {
      availability_zone = "us-east-2b"
      cidr_block        = "10.0.22.0/24"
      tier              = "database"
    }
  }
}

resource "aws_vpc" "main" {
  cidr_block           = "10.0.0.0/16"
  enable_dns_support   = true
  enable_dns_hostnames = true
  instance_tenancy     = "default"

  tags = {
    Name = "cp1-vpc"
  }
}

resource "aws_subnet" "main" {
  for_each = local.subnets

  vpc_id                  = aws_vpc.main.id
  availability_zone       = each.value.availability_zone
  cidr_block              = each.value.cidr_block
  map_public_ip_on_launch = false

  tags = {
    Name = "cp1-${each.key}"
    Tier = each.value.tier
  }
}

resource "aws_internet_gateway" "main" {
  vpc_id = aws_vpc.main.id

  tags = {
    Name = "internet-gateway"
  }
}

resource "aws_nat_gateway" "regional" {
  vpc_id            = aws_vpc.main.id
  availability_mode = "regional"
  connectivity_type = "public"

  # Omit AZ address configuration so AWS manages AZ coverage and Elastic IPs.
  # AWS sets up the NAT gateway's internet route when it creates the gateway.
  depends_on = [aws_internet_gateway.main]

  tags = {
    Name = "regional-nat-gateway"
  }
}

resource "aws_route_table" "tier" {
  for_each = toset(["public", "application", "database"])

  vpc_id = aws_vpc.main.id

  tags = {
    Name = "${each.key}-routes"
    Tier = each.key
  }
}

# Manage only the internet routes. AWS supplies the VPC-local route in each table.
resource "aws_route" "public_default_ipv4" {
  route_table_id         = aws_route_table.tier["public"].id
  destination_cidr_block = "0.0.0.0/0"
  gateway_id             = aws_internet_gateway.main.id
}

resource "aws_route" "application_default_ipv4" {
  route_table_id         = aws_route_table.tier["application"].id
  destination_cidr_block = "0.0.0.0/0"
  nat_gateway_id         = aws_nat_gateway.regional.id
}

resource "aws_route_table_association" "subnet" {
  for_each = local.subnets

  subnet_id      = aws_subnet.main[each.key].id
  route_table_id = aws_route_table.tier[each.value.tier].id
}

resource "aws_flow_log" "main" {
  vpc_id                   = aws_vpc.main.id
  traffic_type             = "ALL"
  max_aggregation_interval = 60
  log_destination_type     = "cloud-watch-logs"
  log_destination          = aws_cloudwatch_log_group.vpc_flow_logs.arn
  iam_role_arn             = aws_iam_role.vpc_flow_logs.arn

  # Install the delivery permissions before enabling the flow log.
  depends_on = [aws_iam_role_policy.vpc_flow_logs]

  tags = {
    Name = "cp1-vpc-flow-logs"
  }
}
