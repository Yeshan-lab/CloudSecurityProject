#################################################
# VPC
#################################################

resource "aws_vpc" "cloudsec_vpc" {
  cidr_block = "10.0.0.0/16"

  tags = {
    Name = "CloudSec-VPC"
  }
}

#################################################
# PUBLIC SUBNET
#################################################

resource "aws_subnet" "public_subnet" {
  vpc_id                  = aws_vpc.cloudsec_vpc.id
  cidr_block              = "10.0.1.0/24"
  map_public_ip_on_launch = true

  tags = {
    Name = "Public-Subnet"
  }
}

#################################################
# INTERNET GATEWAY
#################################################

resource "aws_internet_gateway" "igw" {
  vpc_id = aws_vpc.cloudsec_vpc.id

  tags = {
    Name = "CloudSec-IGW"
  }
}

#################################################
# ROUTE TABLE
#################################################

resource "aws_route_table" "public_rt" {
  vpc_id = aws_vpc.cloudsec_vpc.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.igw.id
  }

  tags = {
    Name = "Public-RouteTable"
  }
}

#################################################
# ROUTE TABLE ASSOCIATION
#################################################

resource "aws_route_table_association" "public_assoc" {
  subnet_id      = aws_subnet.public_subnet.id
  route_table_id = aws_route_table.public_rt.id
}

#################################################
# SECURITY GROUP
#################################################

resource "aws_security_group" "web_sg" {
  name        = "cloudsec-sg"
  description = "Security Group for SMB Baseline"
  vpc_id      = aws_vpc.cloudsec_vpc.id

  ingress {
    description = "SSH"

    from_port = 22
    to_port   = 22
    protocol  = "tcp"

    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description = "HTTP"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description = "HTTPS"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port = 0
    to_port   = 0
    protocol  = "-1"

    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "CloudSec-SG"
  }
}