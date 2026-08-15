#################################################
# IAM GROUP
#################################################

resource "aws_iam_group" "cloud_security_admins" {
  name = "cloud-security-admins"
}

#################################################
# IAM USER
#################################################

resource "aws_iam_user" "cloud_security_user" {
  name = "cloud-security-user"

  tags = {
    Name        = "Cloud Security User"
    Environment = "Project"
  }
}

#################################################
# ADD USER TO GROUP
#################################################

resource "aws_iam_user_group_membership" "membership" {
  user = aws_iam_user.cloud_security_user.name

  groups = [
    aws_iam_group.cloud_security_admins.name
  ]
}

#################################################
# CUSTOM POLICY
#################################################

resource "aws_iam_policy" "s3_read_only" {
  name        = "S3ReadOnlyPolicy"
  description = "Read-only access to S3 bucket"

  policy = jsonencode({
    Version = "2012-10-17"

    Statement = [
      {
        Effect = "Allow"

        Action = [
          "s3:GetObject",
          "s3:ListBucket"
        ]

        Resource = [
          aws_s3_bucket.secure_bucket.arn,
          "${aws_s3_bucket.secure_bucket.arn}/*"
        ]
      }
    ]
  })
}

#################################################
# ATTACH POLICY TO GROUP
#################################################

resource "aws_iam_group_policy_attachment" "attach_policy" {
  group      = aws_iam_group.cloud_security_admins.name
  policy_arn = aws_iam_policy.s3_read_only.arn
}