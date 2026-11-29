###############################################################################
# Pt1.4 - Exercici 2 (Part C): Desplegament amb Terraform
#
# Crea una VPC 10.0.0.0/16 amb 3 subxarxes a us-east-1a i 2 instàncies EC2
# t3.micro amb Amazon Linux 2023 a cadascuna (6 instàncies en total).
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
# Definició de la xarxa segons l'enunciat
###############################################################################
locals {
  subnets = {
    a = { cidr = "10.0.32.0/25", az = "us-east-1a", name = "Subnet A" }
    b = { cidr = "10.0.30.0/23", az = "us-east-1a", name = "Subnet B" }
    c = { cidr = "10.0.33.0/28", az = "us-east-1a", name = "Subnet C" }
  }

  # 2 instàncies per subxarxa => 6 instàncies
  instances = merge([
    for key, subnet in local.subnets : {
      for i in range(1, var.instances_per_subnet + 1) : "${key}-${i}" => {
        subnet_key = key
        index      = i
      }
    }
  ]...)
}

###############################################################################
# VPC
###############################################################################
resource "aws_vpc" "this" {
  cidr_block           = var.vpc_cidr
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = {
    Name = "${var.project_name}-vpc"
  }
}

###############################################################################
# Subxarxes (3)
###############################################################################
resource "aws_subnet" "this" {
  for_each = local.subnets

  vpc_id                  = aws_vpc.this.id
  cidr_block              = each.value.cidr
  availability_zone       = each.value.az
  map_public_ip_on_launch = true

  tags = {
    Name = "${var.project_name}-${each.key}"
  }
}

###############################################################################
# Internet Gateway i taula de rutes (subxarxes públiques)
###############################################################################
resource "aws_internet_gateway" "this" {
  vpc_id = aws_vpc.this.id

  tags = {
    Name = "${var.project_name}-igw"
  }
}

resource "aws_route_table" "public" {
  vpc_id = aws_vpc.this.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.this.id
  }

  tags = {
    Name = "${var.project_name}-rtb-public"
  }
}

resource "aws_route_table_association" "public" {
  for_each = aws_subnet.this

  subnet_id      = each.value.id
  route_table_id = aws_route_table.public.id
}

###############################################################################
# Grup de seguretat
###############################################################################
resource "aws_security_group" "this" {
  name        = "${var.project_name}-sg"
  description = "SSH des de qualsevol origen i ICMP des de dins de la VPC"
  vpc_id      = aws_vpc.this.id

  ingress {
    description = "SSH"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description = "ICMP des de dins de la VPC"
    from_port   = -1
    to_port     = -1
    protocol    = "icmp"
    cidr_blocks = [var.vpc_cidr]
  }

  egress {
    description = "Tot el transit de sortida"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "${var.project_name}-sg"
  }
}

###############################################################################
# Instàncies EC2 (2 per subxarxa = 6)
###############################################################################
resource "aws_instance" "this" {
  for_each = local.instances

  ami                    = data.aws_ami.al2023.id
  instance_type          = var.instance_type
  key_name               = var.key_name
  subnet_id              = aws_subnet.this[each.value.subnet_key].id
  vpc_security_group_ids = [aws_security_group.this.id]

  associate_public_ip_address = true

  user_data = <<-EOF
    #!/bin/bash
    dnf install -y httpd
    systemctl enable --now httpd
    echo "<h1>${var.project_name} - ${each.key}</h1>" > /var/www/html/index.html
  EOF

  tags = {
    Name     = "ec2-${upper(each.value.subnet_key)}-${each.value.index}"
    Subnet   = local.subnets[each.value.subnet_key].name
    Proyecto = var.project_name
  }
}
