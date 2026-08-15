#################################################
# CURRENT AWS ACCOUNT
#################################################

data "aws_caller_identity" "current" {}

#################################################
# CLOUDTRAIL LOG BUCKET
#################################################

resource "aws_s3_bucket" "cloudtrail_logs" {
  bucket = "yeshan-fdo-667512624674-cloudtrail-logs"

  tags = {
    Name        = "CloudTrail Logs"
    Environment = "Project"
  }
}

#################################################
# CLOUDTRAIL BUCKET VERSIONING
#################################################

resource "aws_s3_bucket_versioning" "cloudtrail_versioning" {
  bucket = aws_s3_bucket.cloudtrail_logs.id

  versioning_configuration {
    status = "Enabled"
  }
}

#################################################
# CLOUDTRAIL BUCKET ENCRYPTION
#################################################

resource "aws_s3_bucket_server_side_encryption_configuration" "cloudtrail_encryption" {
  bucket = aws_s3_bucket.cloudtrail_logs.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

#################################################
# CLOUDTRAIL BUCKET POLICY
#################################################

resource "aws_s3_bucket_policy" "cloudtrail_policy" {
  bucket = aws_s3_bucket.cloudtrail_logs.id

  policy = jsonencode({
    Version = "2012-10-17"

    Statement = [
      {
        Sid    = "AWSCloudTrailAclCheck"
        Effect = "Allow"

        Principal = {
          Service = "cloudtrail.amazonaws.com"
        }

        Action   = "s3:GetBucketAcl"
        Resource = aws_s3_bucket.cloudtrail_logs.arn
      },

      {
        Sid    = "AWSCloudTrailWrite"
        Effect = "Allow"

        Principal = {
          Service = "cloudtrail.amazonaws.com"
        }

        Action = "s3:PutObject"

        Resource = "${aws_s3_bucket.cloudtrail_logs.arn}/AWSLogs/${data.aws_caller_identity.current.account_id}/*"

        Condition = {
          StringEquals = {
            "s3:x-amz-acl" = "bucket-owner-full-control"
          }
        }
      }
    ]
  })
}

#################################################
# CLOUDTRAIL
#################################################

resource "aws_cloudtrail" "cloudsec_trail" {
  name           = "cloudsec-trail"
  s3_bucket_name = aws_s3_bucket.cloudtrail_logs.id

  include_global_service_events = true
  is_multi_region_trail         = true
  enable_logging                = true

  tags = {
    Name = "Cloud Security Trail"
  }

  depends_on = [
    aws_s3_bucket_policy.cloudtrail_policy
  ]
}

#################################################
# CLOUDWATCH LOG GROUP
#################################################

resource "aws_cloudwatch_log_group" "vpc_flow_logs" {
  name              = "/aws/vpc/cloudsec-flowlogs"
  retention_in_days = 30

  tags = {
    Name = "CloudSec-FlowLogs"
  }
}

#################################################
# IAM ROLE FOR FLOW LOGS
#################################################

resource "aws_iam_role" "flow_logs_role" {
  name = "CloudSecFlowLogsRole"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"

    Statement = [
      {
        Effect = "Allow"

        Principal = {
          Service = "vpc-flow-logs.amazonaws.com"
        }

        Action = "sts:AssumeRole"
      }
    ]
  })
}

#################################################
# IAM POLICY FOR FLOW LOGS
#################################################

resource "aws_iam_role_policy" "flow_logs_policy" {
  name = "CloudSecFlowLogsPolicy"
  role = aws_iam_role.flow_logs_role.id

  policy = jsonencode({
    Version = "2012-10-17"

    Statement = [
      {
        Effect = "Allow"

        Action = [
          "logs:CreateLogStream",
          "logs:PutLogEvents",
          "logs:DescribeLogGroups",
          "logs:DescribeLogStreams"
        ]

        Resource = "*"
      }
    ]
  })
}

#################################################
# VPC FLOW LOGS
#################################################

resource "aws_flow_log" "vpc_flow_log" {
  log_destination      = aws_cloudwatch_log_group.vpc_flow_logs.arn
  log_destination_type = "cloud-watch-logs"

  iam_role_arn = aws_iam_role.flow_logs_role.arn

  traffic_type = "ALL"
  vpc_id       = aws_vpc.cloudsec_vpc.id

  tags = {
    Name = "CloudSec-VPC-FlowLogs"
  }
}