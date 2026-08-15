output "bucket_name" {
  value = aws_s3_bucket.secure_bucket.bucket
}

output "bucket_arn" {
  value = aws_s3_bucket.secure_bucket.arn
}

output "ec2_public_ip" {
  value = aws_instance.cloudsec_server.public_ip
}

output "ec2_public_dns" {
  value = aws_instance.cloudsec_server.public_dns
}