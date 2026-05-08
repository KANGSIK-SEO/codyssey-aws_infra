terraform {
  required_version = ">= 1.5"
  required_providers {
    aws = { source = "hashicorp/aws", version = "~> 5.0" }
  }
}

provider "aws" {
  region = "ap-northeast-2"  # 서울 리전 강제 (제약사항)
}

# ============ 변수 ============
variable "my_ip_cidr" {
  description = "SSH 접근 허용할 본인 IP (예: 1.2.3.4/32)"
  type        = string
}

variable "ec2_ami" {
  description = "Ubuntu 22.04 LTS AMI (서울 리전)"
  type        = string
  default     = "ami-0f3a440bbcff3d043"  # Ubuntu 22.04 / 시점에 따라 갱신 필요
}

variable "key_pair_name" {
  description = "콘솔에서 생성한 EC2 키페어 이름"
  type        = string
}

# ============ VPC + 서브넷 ============
resource "aws_vpc" "main" {
  cidr_block           = "10.0.0.0/16"
  enable_dns_hostnames = true
  enable_dns_support   = true
  tags = { Name = "codyssey-vpc" }
}

resource "aws_subnet" "public" {
  vpc_id                  = aws_vpc.main.id
  cidr_block              = "10.0.1.0/24"
  availability_zone       = "ap-northeast-2a"
  map_public_ip_on_launch = true
  tags = { Name = "codyssey-public-subnet" }
}

# ============ Internet Gateway + Routing ============
resource "aws_internet_gateway" "main" {
  vpc_id = aws_vpc.main.id
  tags   = { Name = "codyssey-igw" }
}

resource "aws_route_table" "public" {
  vpc_id = aws_vpc.main.id
  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.main.id
  }
  tags = { Name = "codyssey-public-rt" }
}

resource "aws_route_table_association" "public" {
  subnet_id      = aws_subnet.public.id
  route_table_id = aws_route_table.public.id
}

# ============ Security Group (최소권한) ============
# HTTP(80): 0.0.0.0/0
# SSH(22) : 본인 IP만
# 0-65535 전체 개방 금지!
resource "aws_security_group" "web" {
  name        = "codyssey-web-sg"
  description = "Allow HTTP from anywhere, SSH from my IP only"
  vpc_id      = aws_vpc.main.id

  ingress {
    description = "HTTP"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description = "SSH from my IP"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = [var.my_ip_cidr]
  }

  egress {
    description = "All outbound"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = { Name = "codyssey-web-sg" }
}

# ============ EC2 (프리티어 t3.micro) ============
resource "aws_instance" "web" {
  ami                         = var.ec2_ami
  instance_type               = "t3.micro"
  subnet_id                   = aws_subnet.public.id
  vpc_security_group_ids      = [aws_security_group.web.id]
  key_name                    = var.key_pair_name
  associate_public_ip_address = true

  root_block_device {
    volume_size = 8  # 8GiB (제약: 8~10GiB)
    volume_type = "gp3"
  }

  user_data = <<-EOF
    #!/bin/bash
    set -e
    apt-get update -y
    apt-get install -y nginx
    systemctl enable nginx
    systemctl start nginx
    # /health 엔드포인트
    cat > /var/www/html/health <<HEALTH
    OK
    HEALTH
  EOF

  tags = { Name = "codyssey-web" }
}

# ============ 출력 ============
output "public_ip" {
  description = "EC2 퍼블릭 IP"
  value       = aws_instance.web.public_ip
}

output "ssh_command" {
  description = "SSH 접속 명령"
  value       = "ssh -i ${var.key_pair_name}.pem ubuntu@${aws_instance.web.public_ip}"
}

output "verify_curl" {
  description = "헬스체크 검증"
  value       = "curl http://${aws_instance.web.public_ip}/health"
}
