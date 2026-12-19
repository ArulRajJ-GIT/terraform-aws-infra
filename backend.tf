terraform {
  backend "s3" {
    bucket       = "terraform-tfstate-18092026"
    key          = "dev/terraform.tfstate"
    region       = "ap-south-1"
    encrypt      = true
    use_lockfile = true # Native S3 state locking (Terraform >= 1.10)
  }
}