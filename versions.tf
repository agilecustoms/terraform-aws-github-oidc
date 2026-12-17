terraform {
  required_version = ">= 1.5.7"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 6.0" # aws_iam_openid_connect_provider w/o thumbprint_list
    }
  }
}
