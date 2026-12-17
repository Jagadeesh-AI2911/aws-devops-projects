data "aws_availability_zones" "available" {
  state = "available"
}

locals {
  name           = "expense-tracker-${var.environment}"
  azs            = slice(data.aws_availability_zones.available.names, 0, 2)
  public_subnets = ["10.0.1.0/24", "10.0.2.0/24"]
  app_subnets    = ["10.0.11.0/24", "10.0.12.0/24"]
  db_subnets     = ["10.0.21.0/24", "10.0.22.0/24"]
}

resource "aws_vpc" "main" {
  cidr_block           = var.vpc_cidr
  enable_dns_support   = true
  enable_dns_hostnames = true
  tags = {
    Name        = "${local.name}-vpc"
    Environment = var.environment
    Region      = var.aws_region
  }
}

resource "aws_internet_gateway" "main" {
  vpc_id = aws_vpc.main.id
  tags = {
    Name        = "${local.name}-igw"
    Environment = var.environment
    Region      = var.aws_region
  }
}

#subnets
resource "aws_subnet" "public" {
  count             = 2
  vpc_id            = aws_vpc.main.id
  cidr_block        = local.public_subnets[count.index]
  availability_zone = local.azs[count.index]
  tags = {
    Name        = "${local.name}-public-${count.index + 1}"
    Tier        = "Public"
    Environment = var.environment
    Region      = var.aws_region
  }
}

resource "aws_subnet" "app" {
  count             = 2
  vpc_id            = aws_vpc.main.id
  cidr_block        = local.app_subnets[count.index]
  availability_zone = local.azs[count.index]
  tags = {
    Name        = "${local.name}-app-${count.index + 1}"
    Tier        = "app"
    Environment = var.environment
    Region      = var.aws_region
  }
}

resource "aws_subnet" "db" {
  count             = 2
  vpc_id            = aws_vpc.main.id
  cidr_block        = local.db_subnets[count.index]
  availability_zone = local.azs[count.index]
  tags = {
    Name        = "${local.name}-db-${count.index + 1}"
    Tier        = "db"
    Environment = var.environment
    Region      = var.aws_region
  }
}

# NAT gateway (one, to keep cost down)
resource "aws_eip" "nat" {
  domain = "vpc"
  tags = {
    Name        = "${local.name}-nat-eip"
    Environment = var.environment
    Region      = var.aws_region
  }
}

resource "aws_nat_gateway" "main" {
  allocation_id = aws_eip.nat.id
  subnet_id     = aws_subnet.public[0].id
  depends_on    = [aws_internet_gateway.main]
  tags = {
    Name        = "${local.name}-nat"
    Environment = var.environment
    Region      = var.aws_region
  }
}

#Route tables
resource "aws_route_table" "public" {
  vpc_id = aws_vpc.main.id
  tags = {
    Name        = "${local.name}-public-rt"
    Environment = var.environment
    Region      = var.aws_region
  }
}

resource "aws_route" "public_internet" {
  route_table_id         = aws_route_table.public.id
  destination_cidr_block = "0.0.0.0/0"
  gateway_id             = aws_internet_gateway.main.id
}

resource "aws_route_table" "app" {
  vpc_id = aws_vpc.main.id
  tags = {
    Name        = "${local.name}-app-rt"
    Environment = var.environment
    Region      = var.aws_region
  }
}

resource "aws_route" "app_nat" {
  route_table_id         = aws_route_table.app.id
  destination_cidr_block = "0.0.0.0/0"
  gateway_id             = aws_nat_gateway.main.id
}

resource "aws_route_table" "db" {
  vpc_id = aws_vpc.main.id
  tags = {
    Name        = "${local.name}-db-rt"
    Environment = var.environment
    Region      = var.aws_region
  }
}

resource "aws_route_table_association" "public" {
  count          = 2
  subnet_id      = aws_subnet.public[count.index].id
  route_table_id = aws_route_table.public.id
}

resource "aws_route_table_association" "app" {
  count          = 2
  subnet_id      = aws_subnet.app[count.index].id
  route_table_id = aws_route_table.app.id
}

resource "aws_route_table_association" "db" {
  count          = 2
  subnet_id      = aws_subnet.db[count.index].id
  route_table_id = aws_route_table.db.id
}