#################################################
# S3 BUCKET
#################################################

resource "aws_s3_bucket" "secure_bucket" {
  bucket = "yeshan-fdo-667512624674-cloudsec"

  tags = {
    Name        = "Cloud Security Baseline"
    Environment = "Project"
    Owner       = "Yeshan"
  }
}

#################################################
# VERSIONING
#################################################

resource "aws_s3_bucket_versioning" "versioning" {
  bucket = aws_s3_bucket.secure_bucket.id

  versioning_configuration {
    status = "Enabled"
  }
}

#################################################
# SERVER SIDE ENCRYPTION
#################################################

resource "aws_s3_bucket_server_side_encryption_configuration" "encryption" {
  bucket = aws_s3_bucket.secure_bucket.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

#################################################
# BLOCK PUBLIC ACCESS
#################################################

resource "aws_s3_bucket_public_access_block" "public_access" {
  bucket = aws_s3_bucket.secure_bucket.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

#################################################
# BUCKET OWNERSHIP
#################################################

resource "aws_s3_bucket_ownership_controls" "ownership" {
  bucket = aws_s3_bucket.secure_bucket.id

  rule {
    object_ownership = "BucketOwnerEnforced"
  }
}