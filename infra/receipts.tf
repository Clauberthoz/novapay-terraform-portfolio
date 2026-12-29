# O CloudFormation continua responsável pelo bucket.
# Apenas o bloqueio de acesso público faz parte deste módulo.
# Nome de exemplo, sem referência à conta do laboratório.

import {
  to = aws_s3_bucket_public_access_block.receipts
  id = "example-receipts.invalid"
}

resource "aws_s3_bucket_public_access_block" "receipts" {
  bucket = "example-receipts.invalid"

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}
