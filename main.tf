terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 3.0"
    }
  }
}

provider "aws" {
  region = "us-east-1"
}

provider "azurerm" {
  features {}
}

# ==========================================
# 1. REDE (VPC E SUB-REDES)
# ==========================================

resource "aws_vpc" "vpc_techstock_cristiano" {
  cidr_block           = "10.0.0.0/16"
  enable_dns_hostnames = true
  enable_dns_support   = true

  tags = {
    Name = "vpc-techstock-cristiano"
  }
}

# Internet Gateway para tráfego externo
resource "aws_internet_gateway" "igw_techstock" {
  vpc_id = aws_vpc.vpc_techstock_cristiano.id

  tags = {
    Name = "igw-techstock-cristiano"
  }
}

# Sub-rede Pública (para NAT Gateway e ALB futuro)
resource "aws_subnet" "subnet_pub_cristiano" {
  vpc_id            = aws_vpc.vpc_techstock_cristiano.id
  cidr_block        = "10.0.0.0/24"
  availability_zone = "us-east-1a"

  tags = {
    Name = "subnet-pub-cristiano"
  }
}

resource "aws_subnet" "subnet_priv_backend_cristiano" {
  vpc_id            = aws_vpc.vpc_techstock_cristiano.id
  cidr_block        = "10.0.1.0/24"
  availability_zone = "us-east-1a"

  tags = {
    Name = "subnet-priv-backend-cristiano"
  }
}

resource "aws_subnet" "subnet_priv_db_cristiano" {
  vpc_id            = aws_vpc.vpc_techstock_cristiano.id
  cidr_block        = "10.0.2.0/24"
  availability_zone = "us-east-1b"

  tags = {
    Name = "subnet-priv-db-cristiano"
  }
}

# NAT Gateway para saída das sub-redes privadas
resource "aws_eip" "nat_eip" {
  domain = "vpc"
}

resource "aws_nat_gateway" "nat_techstock" {
  allocation_id = aws_eip.nat_eip.id
  subnet_id     = aws_subnet.subnet_pub_cristiano.id

  tags = {
    Name = "nat-techstock-cristiano"
  }

  depends_on = [aws_internet_gateway.igw_techstock]
}

# Tabela de Rotas Pública
resource "aws_route_table" "rt_pub_techstock" {
  vpc_id = aws_vpc.vpc_techstock_cristiano.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.igw_techstock.id
  }

  tags = {
    Name = "rt-pub-techstock-cristiano"
  }
}

resource "aws_route_table_association" "rta_pub_techstock" {
  subnet_id      = aws_subnet.subnet_pub_cristiano.id
  route_table_id = aws_route_table.rt_pub_techstock.id
}

# Tabela de Rotas Privada (direciona saída para o NAT Gateway)
resource "aws_route_table" "rt_priv_techstock" {
  vpc_id = aws_vpc.vpc_techstock_cristiano.id

  route {
    cidr_block     = "0.0.0.0/0"
    nat_gateway_id = aws_nat_gateway.nat_techstock.id
  }

  tags = {
    Name = "rt-priv-techstock-cristiano"
  }
}

resource "aws_route_table_association" "rta_priv_backend" {
  subnet_id      = aws_subnet.subnet_priv_backend_cristiano.id
  route_table_id = aws_route_table.rt_priv_techstock.id
}

resource "aws_route_table_association" "rta_priv_db" {
  subnet_id      = aws_subnet.subnet_priv_db_cristiano.id
  route_table_id = aws_route_table.rt_priv_techstock.id
}

# ==========================================
# 2. FRONTEND (S3 STATIC WEBSITE HOSTING)
# ==========================================

# Criação do Bucket S3
resource "aws_s3_bucket" "frontend_bucket_cristiano" {
  bucket        = "techstock-frontend-cristiano"
  force_destroy = true

  tags = {
    Name = "techstock-frontend-cristiano"
  }
}

# Libera o Bloqueio de Acesso Público para permitir hospedagem de site
resource "aws_s3_bucket_public_access_block" "frontend_bucket_access" {
  bucket = aws_s3_bucket.frontend_bucket_cristiano.id

  block_public_acls       = false
  block_public_policy     = false
  ignore_public_acls      = false
  restrict_public_buckets = false
}

# Ativa o mapeamento do bucket como site estático
resource "aws_s3_bucket_website_configuration" "frontend_website" {
  bucket = aws_s3_bucket.frontend_bucket_cristiano.id

  index_document {
    suffix = "index.html"
  }

  error_document {
    key = "error.html"
  }
}

# Aplica a Política de Leitura Pública obrigatória para o site
resource "aws_s3_bucket_policy" "frontend_policy_cristiano" {
  depends_on = [aws_s3_bucket_public_access_block.frontend_bucket_access]
  bucket     = aws_s3_bucket.frontend_bucket_cristiano.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid       = "PublicReadGetObject"
        Effect    = "Allow"
        Principal = "*"
        Action    = "s3:GetObject"
        Resource  = "${aws_s3_bucket.frontend_bucket_cristiano.arn}/*"
      }
    ]
  })
}

# ==========================================
# 3. SECURITY GROUPS (SEGURANÇA DA REDE)
# ==========================================

# Security Group para o Backend EC2
resource "aws_security_group" "sg_backend_cristiano" {
  name        = "backend-cristiano"
  description = "Permite acesso ao backend do TechStock"
  vpc_id      = aws_vpc.vpc_techstock_cristiano.id

  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    from_port   = 8000
    to_port     = 8000
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "backend-cristiano"
  }
}

# Security Group para o RDS (Banco de Dados)
resource "aws_security_group" "sg_db_cristiano" {
  name        = "db-cristiano"
  description = "Permite conexao do Backend e do Power BI ao Banco de Dados"
  vpc_id      = aws_vpc.vpc_techstock_cristiano.id

  ingress {
    from_port       = 5432
    to_port         = 5432
    protocol        = "tcp"
    security_groups = [aws_security_group.sg_backend_cristiano.id]
  }

  ingress {
    from_port   = 5432
    to_port     = 5432
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "sg-db-cristiano"
  }
}

# ==========================================
# 4. COMPUTAÇÃO (BACKEND EC2)
# ==========================================

resource "aws_instance" "backend_server_cristiano" {
  ami           = "ami-0c7217cdde317cfec" # Ubuntu 22.04 LTS em us-east-1
  instance_type = "t2.micro"

  subnet_id              = aws_subnet.subnet_priv_backend_cristiano.id
  vpc_security_group_ids = [aws_security_group.sg_backend_cristiano.id]
  key_name               = "vockey"

  tags = {
    Name = "ec2-backend-techstock-cristiano"
  }
}

# ==========================================
# 5. DADOS (RDS POSTGRESQL PARA POWER BI)
# ==========================================

resource "aws_db_subnet_group" "rds_subnet_group_cristiano" {
  name       = "rds-subnet-group-cristiano"
  subnet_ids = [aws_subnet.subnet_priv_backend_cristiano.id, aws_subnet.subnet_priv_db_cristiano.id]

  tags = {
    Name = "rds-subnet-group-cristiano"
  }
}

resource "aws_db_instance" "postgres_db_cristiano" {
  allocated_storage      = 20
  max_allocated_storage  = 100
  db_name                = "techstockdb"
  engine                 = "postgres"
  engine_version         = "15"
  instance_class         = "db.t3.micro"
  username               = "techstock_admin"
  password               = "SenhaSeguraTechStock2026!"
  db_subnet_group_name   = aws_db_subnet_group.rds_subnet_group_cristiano.name
  vpc_security_group_ids = [aws_security_group.sg_db_cristiano.id]
  skip_final_snapshot    = true
  publicly_accessible    = false

  tags = {
    Name = "rds-postgres-techstock-cristiano"
  }
}

# ==========================================
# 5. DADOS (RDS POSTGRESQL PARA POWER BI)
# ==========================================

# ... (bloco rds mantido, apenas para referência de posicionamento)

# ==========================================
# 6. CONECTIVIDADE VPN (LADO AWS)
# ==========================================

# Gateway Privado Virtual (O lado da AWS do túnel VPN)
resource "aws_vpn_gateway" "vgw_techstock_cristiano" {
  vpc_id = aws_vpc.vpc_techstock_cristiano.id

  tags = {
    Name = "vgw-techstock-cristiano"
  }
}

# Customer Gateway (Representa o Gateway da Azure na AWS)
# IMPORTANTE: O IP 'bgp_asn' e 'public_ip' serão ajustados após o setup da Azure
resource "aws_customer_gateway" "cgw_to_azure_cristiano" {
  bgp_asn    = 65000
  ip_address = "1.2.3.4" # Placeholder: Substituir pelo IP Público do VPN Gateway da Azure
  type       = "ipsec.1"

  tags = {
    Name = "cgw-to-azure-cristiano"
  }
}

# Conexão VPN (Configuração do Túnel IPSec)
# Esta configuração será finalizada quando tivermos os dados da Azure
resource "aws_vpn_connection" "vpn_aws_azure_cristiano" {
  vpn_gateway_id      = aws_vpn_gateway.vgw_techstock_cristiano.id
  customer_gateway_id = aws_customer_gateway.cgw_to_azure_cristiano.id
  type                = "ipsec.1"
  static_routes_only  = true

  tags = {
    Name = "vpn-aws-azure-cristiano"
  }
}

# ==========================================
# 7. OUTPUTS (ORGANIZADOS NO FINAL)
# ==========================================

output "s3_website_url" {
  value       = aws_s3_bucket_website_configuration.frontend_website.website_endpoint
  description = "URL publica do Frontend do TechStock"
}

output "vpc_id" {
  value       = aws_vpc.vpc_techstock_cristiano.id
  description = "ID da VPC criada para a Honey Badger"
}

output "backend_private_ip" {
  value       = aws_instance.backend_server_cristiano.private_ip
  description = "IP Privado da EC2 do Backend"
}

output "rds_endpoint" {
  value       = aws_db_instance.postgres_db_cristiano.endpoint
  description = "Endpoint de conexao do Banco de Dados para o Power BI"
}
