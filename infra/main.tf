# ─────────────────────────────────────────
# VPC par défaut + subnets
# ─────────────────────────────────────────

# On lit le VPC par défaut (on NE le gère PAS)
data "aws_vpc" "default" {
  default = true
}

# On récupère les subnets du VPC par défaut
data "aws_subnets" "default" {
  filter {
    name   = "vpc-id"
    values = [data.aws_vpc.default.id]
  }
}

# ─────────────────────────────────────────
# Security Group pour SSH
# ─────────────────────────────────────────

resource "aws_security_group" "ansible_lab" {
  name_prefix = "ansible-lab-sg-"
  description = "Allow SSH from my IP for Ansible lab"
  vpc_id      = data.aws_vpc.default.id

  ingress {
    description = "SSH from my IP"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = [var.my_ip_cidr]
  }

  ingress {
    description = "HTTP from my IP"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = [var.my_ip_cidr]
  }

  egress {
    description = "Allow all egress for updates"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "ansible-lab-sg"
  }
}

# ─────────────────────────────────────────
# AMI Ubuntu récente
# ─────────────────────────────────────────

data "aws_ami" "ubuntu" {
  owners      = ["099720109477"] # Canonical
  most_recent = true

  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd/ubuntu-jammy-22.04-amd64-server-*"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}

# ─────────────────────────────────────────
# IAM role pour l'instance (SSM + bonnes pratiques)
# ─────────────────────────────────────────

data "aws_iam_policy" "ssm_core" {
  arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}

resource "aws_iam_role" "ansible_lab" {
  name_prefix = "ansible-lab-ec2-"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "ec2.amazonaws.com"
        }
      }
    ]
  })

  tags = {
    Name = "ansible-lab-ec2-role"
  }
}

resource "aws_iam_role_policy_attachment" "ansible_lab_ssm" {
  role       = aws_iam_role.ansible_lab.name
  policy_arn = data.aws_iam_policy.ssm_core.arn
}

resource "aws_iam_instance_profile" "ansible_lab" {
  name_prefix = "ansible-lab-ec2-"
  role        = aws_iam_role.ansible_lab.name
}

# ─────────────────────────────────────────
# EC2 pour les labs Ansible
# ─────────────────────────────────────────

resource "aws_instance" "ansible_lab" {
  #checkov:skip=CKV_AWS_88: Public IP required to ssh from local machine for this lab
  ami           = data.aws_ami.ubuntu.id
  instance_type = var.instance_type

  # on prend le premier subnet du VPC par défaut
  subnet_id = data.aws_subnets.default.ids[0]

  vpc_security_group_ids      = [aws_security_group.ansible_lab.id]
  key_name                    = var.ssh_key_name
  associate_public_ip_address = true
  iam_instance_profile        = aws_iam_instance_profile.ansible_lab.name
  monitoring                  = true
  ebs_optimized               = true

  metadata_options {
    http_tokens = "required"
  }

  root_block_device {
    encrypted             = true
    delete_on_termination = true
  }

  tags = {
    Name = "ansible-lab-ec2"
  }
}
