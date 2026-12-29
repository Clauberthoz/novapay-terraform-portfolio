# Versão pública do laboratório NovaPay após a correção e a mudança de tags.
# IDs, nomes físicos, perfil e zona são exemplos. Não aplicar esta cópia.
# Na primeira etapa, o plano admitia apenas importações, sem outras mudanças.

import {
  to = aws_security_group.legacy
  id = "sg-0abcde12345abcdef"
}

import {
  to = aws_instance.payouts_legacy
  id = "i-0abc123def4567890"
}

import {
  to = aws_ebs_volume.payouts_data_old
  id = "vol-0defabc12345abcde"
}

resource "aws_security_group" "legacy" {
  name        = "example-legacy-sg"
  description = "payouts server (old)"
  vpc_id      = "vpc-0abcdef1234567890"

  # O grupo tinha duas entradas públicas (22 e 8081). O conjunto vazio
  # remove as duas. Omitir o argumento manteria as regras existentes.
  ingress = []

  egress {
    protocol    = "-1"
    from_port   = 0
    to_port     = 0
    cidr_blocks = ["0.0.0.0/0"]
  }

  # A tag project vem de default_tags no provider (versions.tf).
  tags = {
    Name         = "example-legacy-sg"
    "managed-by" = "terraform"
  }

  # Esta opção local do Terraform veio nula na importação.
  lifecycle {
    ignore_changes = [revoke_rules_on_delete]
  }
}

resource "aws_instance" "payouts_legacy" {
  ami                    = "ami-0abc1234def567890"
  instance_type          = "t4g.micro"
  subnet_id              = "subnet-0fedcba9876543210"
  vpc_security_group_ids = [aws_security_group.legacy.id]
  iam_instance_profile   = "example-instance-profile"

  monitoring                           = false
  ebs_optimized                        = false
  source_dest_check                    = true
  disable_api_termination              = false
  disable_api_stop                     = false
  instance_initiated_shutdown_behavior = "stop"

  metadata_options {
    http_endpoint               = "enabled"
    http_tokens                 = "required"
    http_put_response_hop_limit = 2
    http_protocol_ipv6          = "disabled"
    instance_metadata_tags      = "disabled"
  }

  root_block_device {
    volume_type           = "gp3"
    volume_size           = 8
    iops                  = 3000
    throughput            = 125
    encrypted             = false
    delete_on_termination = true

    tags = {
      Name         = "example-payouts-legacy-root"
      project      = "novapay"
      "managed-by" = "hand"
    }
  }

  # A tag project vem de default_tags no provider (versions.tf).
  tags = {
    Name         = "example-payouts-legacy"
    "managed-by" = "terraform"
  }

  # A configuração de inicialização da instância fica fora do repositório.
  lifecycle {
    ignore_changes = [user_data, user_data_base64]
  }
}

resource "aws_ebs_volume" "payouts_data_old" {
  availability_zone = "us-west-2a"
  size              = 30
  type              = "gp3"
  iops              = 3000
  throughput        = 125
  encrypted         = false

  # A tag project vem de default_tags no provider (versions.tf).
  tags = {
    Name         = "example-payouts-data-old"
    "managed-by" = "terraform"
  }

  # Esta opção local do Terraform veio nula na importação.
  lifecycle {
    ignore_changes = [final_snapshot]
  }
}
