###############################################################################
# Pt2.2 - Infraestructura bàsica a AWS amb Terraform
#
# - VPC-03 (10.0.0.0/16)
# - 2 subxarxes públiques: A (us-east-1a, 10.0.1.0/24) i B (us-east-1b, 10.0.2.0/24)
# - Internet Gateway + taula de rutes pública
# - Security group: SSH obert, ICMP només des de la VPC, egress total
# - 2 instàncies t3.micro (Amazon Linux) amb clau vockey: ec2-a i ec2-b
###############################################################################

terraform {
  required_version = ">= 1.5.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = var.region
}

###############################################################################
# AMI d'Amazon Linux 2023
###############################################################################
data "aws_ami" "al2023" {
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["al2023-ami-2023.*-x86_64"]
  }

  filter {
    name   = "architecture"
    values = ["x86_64"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }

  filter {
    name   = "state"
    values = ["available"]
  }
}

###############################################################################
# VPC-03
###############################################################################
resource "aws_vpc" "vpc03" {
  cidr_block           = var.vpc_cidr
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = {
    Name = "VPC-03"
  }
}

###############################################################################
# Subxarxes públiques
###############################################################################
resource "aws_subnet" "public_a" {
  vpc_id                  = aws_vpc.vpc03.id
  cidr_block              = var.subnet_a_cidr
  availability_zone       = "us-east-1a"
  map_public_ip_on_launch = true

  tags = {
    Name = "Public Subnet A"
  }
}

resource "aws_subnet" "public_b" {
  vpc_id                  = aws_vpc.vpc03.id
  cidr_block              = var.subnet_b_cidr
  availability_zone       = "us-east-1b"
  map_public_ip_on_launch = true

  tags = {
    Name = "Public Subnet B"
  }
}

###############################################################################
# Internet Gateway
###############################################################################
resource "aws_internet_gateway" "igw" {
  vpc_id = aws_vpc.vpc03.id

  tags = {
    Name = "VPC-03-IGW"
  }
}

###############################################################################
# Taula de rutes pública
###############################################################################
resource "aws_route_table" "public" {
  vpc_id = aws_vpc.vpc03.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.igw.id
  }

  tags = {
    Name = "VPC-03-RT-Public"
  }
}

resource "aws_route_table_association" "public_a" {
  subnet_id      = aws_subnet.public_a.id
  route_table_id = aws_route_table.public.id
}

resource "aws_route_table_association" "public_b" {
  subnet_id      = aws_subnet.public_b.id
  route_table_id = aws_route_table.public.id
}

###############################################################################
# Grup de seguretat
###############################################################################
resource "aws_security_group" "web" {
  name        = "VPC-03-SG-Web"
  description = "SSH obert, ICMP des de la VPC i sortida total"
  vpc_id      = aws_vpc.vpc03.id

  # SSH des de qualsevol lloc
  ingress {
    description = "SSH des de qualsevol origen"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # ICMP només des de dins de la VPC
  ingress {
    description = "ICMP nomes des de dins de la VPC"
    from_port   = -1
    to_port     = -1
    protocol    = "icmp"
    cidr_blocks = [var.vpc_cidr]
  }

  # Tot el transit de sortida
  egress {
    description = "Tot el transit de sortida"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "VPC-03-SG-Web"
  }
}

###############################################################################
# Instàncies EC2: ec2-a (subnet A) i ec2-b (subnet B)
###############################################################################
resource "aws_instance" "ec2_a" {
  ami                    = data.aws_ami.al2023.id
  instance_type          = var.instance_type
  key_name               = var.key_name
  subnet_id              = aws_subnet.public_a.id
  vpc_security_group_ids = [aws_security_group.web.id]

  associate_public_ip_address = true

  tags = {
    Name = "ec2-a"
  }
}

resource "aws_instance" "ec2_b" {
  ami                    = data.aws_ami.al2023.id
  instance_type          = var.instance_type
  key_name               = var.key_name
  subnet_id              = aws_subnet.public_b.id
  vpc_security_group_ids = [aws_security_group.web.id]

  associate_public_ip_address = true

  tags = {
    Name = "ec2-b"
  }
}
