resource "random_id" "bucket_suffix" {
  byte_length = 4
}

# --- Networking Module ---
module "networking" {
  source = "./modules/networking"

  project_name        = var.project_name
  environment         = var.environment
  vpc_cidr            = var.vpc_cidr
  public_subnet_cidrs = var.public_subnet_cidrs
  availability_zones  = var.availability_zones
  ssh_allowed_cidr    = var.ssh_allowed_cidr
}

# --- S3 Bucket (Versioning, Encryption, Public Access Block) ---
resource "aws_s3_bucket" "app_bucket" {
  bucket = "${var.project_name}-${var.environment}-assets-${random_id.bucket_suffix.hex}"
}

resource "aws_s3_bucket_versioning" "app_bucket" {
  bucket = aws_s3_bucket.app_bucket.id
  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "app_bucket" {
  bucket = aws_s3_bucket.app_bucket.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
    bucket_key_enabled = true
  }
}

resource "aws_s3_bucket_public_access_block" "app_bucket" {
  bucket = aws_s3_bucket.app_bucket.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

# --- IAM Role & Instance Profile (Least-Privilege) ---
data "aws_iam_policy_document" "ec2_assume_role" {
  statement {
    actions = ["sts:AssumeRole"]
    principals {
      type        = "Service"
      identifiers = ["ec2.amazonaws.com"]
    }
  }
}

resource "aws_iam_role" "ec2_role" {
  name               = "${var.project_name}-${var.environment}-ec2-role"
  assume_role_policy = data.aws_iam_policy_document.ec2_assume_role.json
}

data "aws_iam_policy_document" "s3_least_privilege" {
  statement {
    sid    = "AllowReadWriteAppBucketObjects"
    effect = "Allow"
    actions = [
      "s3:GetObject",
      "s3:PutObject",
      "s3:ListBucket"
    ]
    resources = [
      aws_s3_bucket.app_bucket.arn,
      "${aws_s3_bucket.app_bucket.arn}/*"
    ]
  }
}

resource "aws_iam_policy" "ec2_s3_policy" {
  name        = "${var.project_name}-${var.environment}-s3-access"
  description = "Least-privilege S3 access scoped to the application bucket"
  policy      = data.aws_iam_policy_document.s3_least_privilege.json
}

resource "aws_iam_role_policy_attachment" "ec2_s3_attach" {
  role       = aws_iam_role.ec2_role.name
  policy_arn = aws_iam_policy.ec2_s3_policy.arn
}

resource "aws_iam_instance_profile" "ec2_profile" {
  name = "${var.project_name}-${var.environment}-ec2-profile"
  role = aws_iam_role.ec2_role.name
}

# --- Compute Module ---
module "compute" {
  source = "./modules/compute"

  project_name          = var.project_name
  environment           = var.environment
  subnet_id             = module.networking.public_subnet_ids[0]
  security_group_id     = module.networking.web_sg_id
  instance_type         = var.instance_type
  ami_id                = var.ami_id
  iam_instance_profile  = aws_iam_instance_profile.ec2_profile.name
  s3_bucket_name        = aws_s3_bucket.app_bucket.id
}