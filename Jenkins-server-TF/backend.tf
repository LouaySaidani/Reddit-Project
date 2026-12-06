terraform {
  backend "s3" {
    bucket         = "CHANGE-ME-tfstate-bucket" # ID AWS masqué
    region         = "us-east-1"
    key            = "Reddit-Project/Jenkins-Server-TF/terraform.tfstate"
    dynamodb_table = "Lock-Files"
    encrypt        = true
  }
  required_version = ">= 1.5.0"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 5.0"
    }
  }
}
