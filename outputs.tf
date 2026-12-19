output "vpc_id" {
  description = "ID of the provisioned VPC"
  value       = module.networking.vpc_id
}

output "public_subnet_ids" {
  description = "IDs of the two public subnets"
  value       = module.networking.public_subnet_ids
}

output "ec2_instance_id" {
  description = "ID of the EC2 web server instance"
  value       = module.compute.instance_id
}

output "elastic_ip" {
  description = "Elastic IP attached to the EC2 instance"
  value       = module.compute.elastic_ip
}

output "application_url" {
  description = "HTTP URL to access the deployed Nginx landing page"
  value       = "http://${module.compute.elastic_ip}"
}

output "s3_bucket_name" {
  description = "Name of the secured S3 bucket"
  value       = aws_s3_bucket.app_bucket.id
}

output "iam_role_arn" {
  description = "ARN of the EC2 IAM role"
  value       = aws_iam_role.ec2_role.arn
}