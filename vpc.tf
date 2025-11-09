resource "aws_vpc" "main" {
  cidr_block           = var.vpc_cidr
  enable_dns_hostnames = true
  enable_dns_support   = true

  tags = {
    Name = "project-2-vpc"
  }
}


resource "aws_internet_gateway" "main" {
  vpc_id = aws_vpc.main.id
  tags = {
    Name = "terraform-project-igw"
  }
}

#public section
resource "aws_subnet" "public" {
  count                   = length(var.availability_zones)
  vpc_id                  = aws_vpc.main.id
  cidr_block              = cidrsubnet(var.vpc_cidr, 8, count.index)
  availability_zone       = var.availability_zones[count.index]
  map_public_ip_on_launch = true
  tags = {
    Name = "public-subnet-${count.index + 1}"
  }
}

resource "aws_route_table" "public" {
  vpc_id = aws_vpc.main.id
  tags = {
    Name = "Public Subnet Route Table"
  }
}

resource "aws_route" "public_subnet_internet_access" {
  route_table_id         = aws_route_table.public.id
  destination_cidr_block = "0.0.0.0/0"
  gateway_id             = aws_internet_gateway.main.id
}

resource "aws_route_table_association" "public" {
  count          = length(var.availability_zones)
  subnet_id      = aws_subnet.public[count.index].id
  route_table_id = aws_route_table.public.id
}

#Private section
resource "aws_subnet" "private" {
  count                   = length(var.availability_zones)
  vpc_id                  = aws_vpc.main.id
  cidr_block              = cidrsubnet(var.vpc_cidr, 8, count.index + 11)
  availability_zone       = var.availability_zones[count.index]
  map_public_ip_on_launch = false

  tags = {
    Name = "private-subnet-${count.index + 1}"
  }
}

resource "aws_eip" "private_nat" {
  count      = var.nat_gateway_count
  domain     = "vpc"
  tags       = { Name = "${var.tag_project}-nat-eip" }
  depends_on = [aws_internet_gateway.main]
}

resource "aws_nat_gateway" "private_nat" {
  count         = var.nat_gateway_count
  allocation_id = aws_eip.private_nat[count.index].id
  subnet_id     = aws_subnet.public[count.index].id
  tags = {
    Name = "${var.tag_project}-private-nat-gateway-${count.index + 1}"
  }
  depends_on = [aws_internet_gateway.main]
}

resource "aws_route_table" "private_to_web" {
  count  = length(var.availability_zones) # Create a route table for each AZ because nat gateways are AZ specific
  vpc_id = aws_vpc.main.id
  tags = {
    Name = "${var.tag_project}-private_to_web-rt-${count.index + 1}"
  }
}

# 3. Route connects them
resource "aws_route" "private_to_web_internet" {
  count                  = length(var.availability_zones)
  route_table_id         = aws_route_table.private_to_web[count.index].id
  destination_cidr_block = "0.0.0.0/0"
  nat_gateway_id         = aws_nat_gateway.private_nat[count.index % var.nat_gateway_count].id
}

resource "aws_route_table_association" "private_to_web" {
  count          = length(var.availability_zones)
  subnet_id      = aws_subnet.private[count.index].id
  route_table_id = aws_route_table.private_to_web[count.index].id
}

#Database section
resource "aws_subnet" "database" {
  count                   = length(var.availability_zones)
  vpc_id                  = aws_vpc.main.id
  cidr_block              = cidrsubnet(var.vpc_cidr, 8, count.index + 21)
  availability_zone       = var.availability_zones[count.index]
  map_public_ip_on_launch = false
  tags = {
    Name = "database-subnet-${count.index + 1}"
  }
}

resource "aws_route_table" "database" {
  vpc_id = aws_vpc.main.id
  tags   = { Name = "${var.tag_project}-private-db-rt" }
}

resource "aws_route_table_association" "database" {
  count          = length(var.availability_zones)
  subnet_id      = aws_subnet.database[count.index].id
  route_table_id = aws_route_table.database.id
}


#Cloud watch logs

# 1. CloudWatch Log Group
resource "aws_cloudwatch_log_group" "flow_logs" {
  name              = "${var.tag_project}-vpc-flow-logs"
  retention_in_days = var.log_retention_in_days
  tags = {
    Name = "${var.tag_project}-vpc-flow-logs"
  }
}

# 2. IAM Assume Role Policy Document
data "aws_iam_policy_document" "flow_logs_assume_role" {
  statement {
    effect = "Allow"
    principals {
      type        = "Service"
      identifiers = ["vpc-flow-logs.amazonaws.com"]
    }
    actions = ["sts:AssumeRole"]
  }
}

# 3. IAM Role
resource "aws_iam_role" "flow_logs" {
  name               = "${var.tag_project}-vpc-flow-logs-role"
  assume_role_policy = data.aws_iam_policy_document.flow_logs_assume_role.json
}

# 4. IAM Permissions Policy Document
data "aws_iam_policy_document" "flow_logs_policy" {
  statement {
    effect = "Allow"

    actions = [
      "logs:CreateLogGroup",
      "logs:CreateLogStream",
      "logs:PutLogEvents",
      "logs:DescribeLogGroups",
      "logs:DescribeLogStreams",
    ]

    resources = ["*"]
  }
}

# 5. IAM Policy
resource "aws_iam_policy" "flow_logs" {
  name   = "${var.tag_project}-vpc-flow-logs-policy"
  policy = data.aws_iam_policy_document.flow_logs_policy.json
}

# 6. Attach Policy to Role
resource "aws_iam_role_policy_attachment" "flow_logs" {
  role       = aws_iam_role.flow_logs.id
  policy_arn = aws_iam_policy.flow_logs.arn
}

# 7. VPC Flow Log
resource "aws_flow_log" "main" {
  vpc_id          = aws_vpc.main.id
  traffic_type    = "ALL"
  iam_role_arn    = aws_iam_role.flow_logs.arn
  log_destination = aws_cloudwatch_log_group.flow_logs.arn
  tags            = { Name = "${var.tag_project}-vpc-flow-log" }
}