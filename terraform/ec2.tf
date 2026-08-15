#################################################
# EC2 INSTANCE
#################################################

resource "aws_instance" "cloudsec_server" {
  ami           = "ami-0734cbe7f841a2e9b"
  instance_type = "t3.micro"

  subnet_id = aws_subnet.public_subnet.id

  vpc_security_group_ids = [
    aws_security_group.web_sg.id
  ]

  key_name = "cloudsec-key"

  metadata_options {
    http_endpoint = "enabled"
    http_tokens   = "required"
  }

  tags = {
    Name = "CloudSec-Server"
  }
}