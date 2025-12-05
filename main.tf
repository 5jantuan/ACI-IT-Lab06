terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.5"
    }
  }

  backend "s3" {
    bucket  = "my-tf-state-aci-it"   # уже создан вручную
    key     = "terraform.tfstate"
    region  = "eu-central-1"
    encrypt = true
  }
}

provider "aws" {
  region = var.aws_region
}

# Генератор случайного суффикса для S3
resource "random_id" "bucket_suffix" {
  byte_length = 4
}

# S3 bucket с уникальным именем
resource "aws_s3_bucket" "my_bucket" {
  bucket = "my-simple-bucket-${var.env}-${random_id.bucket_suffix.hex}"
}

# EC2 instance Free Tier
resource "aws_instance" "web" {
  ami           = "ami-03b7a7ce915b46b75"
  instance_type = "t3.micro"

  tags = {
    Name = "WebServer-${var.env}"
  }
}
