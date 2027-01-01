resource "aws_vpc" "main" {
  cidr_block = var.vpc_cidr
  tags = {
    "Name" = "production-vpc"
  }
}

resource "aws_internet_gateway" "igw" {
  vpc_id = aws_vpc.main.id

  tags = {
    "Name" = "production-igw"
  }
}

resource "aws_subnet" "public_subnet" {
  count = length(var.public_subnet_cidr)
  vpc_id = aws_vpc.main.id
  availability_zone = data.aws_availability_zones.available.names[count.index]
  cidr_block = var.public_subnet_cidr[count.index]
  map_public_ip_on_launch = true
  tags = {
    "Name" = "public-subnet"
  }
}

resource "aws_route_table" "rt" {
  vpc_id = aws_vpc.main.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.igw.id
  }

  tags = {
    "Name" = "public-route-table"
  }
}

resource "aws_route_table_association" "rt_association" {
  count = length(var.public_subnet_cidr)
  subnet_id = aws_subnet.public_subnet[count.index].id
  route_table_id = aws_route_table.rt.id
}

resource "aws_eip" "monitoring" {
  instance   = aws_instance.monitoring.id
  domain     = "vpc"
  depends_on = [aws_internet_gateway.igw]
}

output "monitoring_ip" {
  value = aws_eip.monitoring.public_ip
}