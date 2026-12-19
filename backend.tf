terraform {
  backend "s3" {
    bucket       = "aws-infra-tfstate-bucket-name"
    key          = "dev/terraform.tfstate"
    region       = "ap-south-1"
    encrypt      = true
    use_lockfile = true # Native S3 state locking (Terraform >= 1.10)
  }
}