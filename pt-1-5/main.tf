# Recursos principals del projecte pt-1-5
# Xarxa (VPC, subnets, IGW, rutes), seguretat (SG), càlcul (EC2) i S3.

data "aws_caller_identity" "current" {}

# Tags comuns: s'apliquen a tots els recursos per poder-los identificar.
locals {
  common_tags = {
    Project = var.project_name
    Managed = "terraform"
  }
}

# ---------------------------------------------------------------------------
# Pas 2: Xarxa i subxarxes
# ---------------------------------------------------------------------------

# VPC principal amb el CIDR indicat per paràmetre.
resource "aws_vpc" "main" {
  cidr_block           = var.vpc_cidr
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = merge(local.common_tags, {
    Name = "${var.project_name}-vpc"
  })
}

# Subnets públiques: una per cada valor de subnet_count.
# cidrsubnet parteix el CIDR de la VPC en blocs /24 sense solapar-se.
resource "aws_subnet" "public" {
  count = var.subnet_count

  vpc_id                  = aws_vpc.main.id
  cidr_block              = cidrsubnet(var.vpc_cidr, 8, count.index)
  map_public_ip_on_launch = true
  availability_zone       = data.aws_availability_zones.available.names[count.index % length(data.aws_availability_zones.available.names)]

  tags = merge(local.common_tags, {
    Name = "${var.project_name}-public-${count.index}"
    Tier = "public"
  })
}

# Subnets privades: continuen el rang a partir de les públiques.
resource "aws_subnet" "private" {
  count = var.subnet_count

  vpc_id            = aws_vpc.main.id
  cidr_block        = cidrsubnet(var.vpc_cidr, 8, count.index + var.subnet_count)
  availability_zone = data.aws_availability_zones.available.names[count.index % length(data.aws_availability_zones.available.names)]

  tags = merge(local.common_tags, {
    Name = "${var.project_name}-private-${count.index}"
    Tier = "private"
  })
}

# Zona de disponibilitat disponibles a la regió.
data "aws_availability_zones" "available" {
  state = "available"
}

# Internet Gateway per donar sortida a Internet a la VPC.
resource "aws_internet_gateway" "igw" {
  vpc_id = aws_vpc.main.id

  tags = merge(local.common_tags, {
    Name = "${var.project_name}-igw"
  })
}

# Taula de rutes pública amb ruta per defecte cap a l'IGW.
resource "aws_route_table" "public" {
  vpc_id = aws_vpc.main.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.igw.id
  }

  tags = merge(local.common_tags, {
    Name = "${var.project_name}-public-rt"
  })
}

# Associació de la taula pública a cada subnet pública.
resource "aws_route_table_association" "public" {
  count = var.subnet_count

  subnet_id      = aws_subnet.public[count.index].id
  route_table_id = aws_route_table.public.id
}

# ---------------------------------------------------------------------------
# Pas 3: Seguretat i instàncies EC2
# ---------------------------------------------------------------------------

# Security group de les instàncies.
resource "aws_security_group" "web" {
  name        = "${var.project_name}-sg"
  description = "Allow HTTP, restricted SSH, internal ICMP and all egress"
  vpc_id      = aws_vpc.main.id

  # HTTP obert a tothom.
  ingress {
    description = "HTTP from anywhere"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # SSH només des del CIDR indicat a my_ip.
  ingress {
    description = "SSH only from my_ip"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = [var.my_ip]
  }

  # ICMP només des de dins de la VPC.
  ingress {
    description = "ICMP only from VPC"
    from_port   = -1
    to_port     = -1
    protocol    = "icmp"
    cidr_blocks = [var.vpc_cidr]
  }

  # Tot el tràfic de sortida permès.
  egress {
    description = "Egress total"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = merge(local.common_tags, {
    Name = "${var.project_name}-sg"
  })
}

# Instàncies públiques amb IP pública assignada.
resource "aws_instance" "public" {
  count = var.instance_count

  ami                         = var.instance_ami
  instance_type               = var.instance_type
  subnet_id                   = aws_subnet.public[count.index % var.subnet_count].id
  associate_public_ip_address = true
  vpc_security_group_ids      = [aws_security_group.web.id]

  tags = merge(local.common_tags, {
    Name = "${var.project_name}-public-${count.index}"
  })

  # Les instàncies necessiten la ruta pública per sortir a Internet.
  depends_on = [aws_route_table_association.public]
}

# Instàncies privades sense IP pública.
resource "aws_instance" "private" {
  count = var.instance_count

  ami                    = var.instance_ami
  instance_type          = var.instance_type
  subnet_id              = aws_subnet.private[count.index % var.subnet_count].id
  vpc_security_group_ids = [aws_security_group.web.id]

  tags = merge(local.common_tags, {
    Name = "${var.project_name}-private-${count.index}"
  })

  depends_on = [aws_route_table_association.public]
}

# ---------------------------------------------------------------------------
# Pas 4: Bucket S3 condicional
# ---------------------------------------------------------------------------

# Només es crea si create_s3_bucket és cert (count 0 o 1).
resource "aws_s3_bucket" "this" {
  count = var.create_s3_bucket ? 1 : 0

  bucket = lower("${var.project_name}-${data.aws_caller_identity.current.account_id}")

  # El lab d'AWS Academy bloqueja la lectura de la configuració de
  # retenció (object lock), per això la fixem explícitament a false.
  object_lock_enabled = false

  tags = merge(local.common_tags, {
    Name = "${var.project_name}-bucket"
  })
}

# Bloqueja l'accés públic al bucket.
resource "aws_s3_bucket_public_access_block" "this" {
  count = var.create_s3_bucket ? 1 : 0

  bucket = aws_s3_bucket.this[0].id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}
