resource "aws_instance" "monitoring" {
  ami = data.aws_ami.ubuntu.id
  instance_type = var.mon-instance_type
  subnet_id = aws_subnet.public_subnet[0].id
  vpc_security_group_ids = [aws_security_group.monitoring.id]
  iam_instance_profile = aws_iam_instance_profile.monitoring-profile.name

  root_block_device {
    encrypted   = true
    volume_type = "gp3"
    volume_size = 20
  }

  tags = {
    Name = "monitoring-server"
  }
}

resource "aws_s3_bucket" "ansible_transfers" {
  bucket_prefix = "ansible-ssm-transfers-"
}

resource "aws_s3_bucket_public_access_block" "ansible_transfers" {
  bucket = aws_s3_bucket.ansible_transfers.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

