terraform {
  required_version = ">= 1.17.0, < 2.0.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }

  # Bucket de exemplo. O backend do laboratório usou um bucket versionado
  # criado previamente. A região é informada na inicialização do backend.
  backend "s3" {
    bucket  = "example-tfstate.invalid"
    key     = "infra/terraform.tfstate"
    encrypt = true
  }
}

# O provider lê a região de AWS_DEFAULT_REGION.
provider "aws" {
  default_tags {
    tags = {
      project = "novapay"
    }
  }
}
