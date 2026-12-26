data "aws_caller_identity" "current" {}

resource "aws_db_subnet_group" "this" {
  name       = "niletech-db"
  subnet_ids = [var.subnet_ids["private-data-a"], var.subnet_ids["private-data-b"]]
}

resource "aws_db_instance" "this" {
  identifier                  = "niletech-db"
  engine                      = "mysql"
  engine_version              = "8.4"
  instance_class              = "db.t3.micro"
  allocated_storage           = 20
  db_name                     = "niletech"
  username                    = "niletech_admin"
  manage_master_user_password = true
  storage_encrypted           = true
  multi_az                    = var.db_multi_az
  db_subnet_group_name        = aws_db_subnet_group.this.name
  vpc_security_group_ids      = [aws_security_group.db.id]
  publicly_accessible         = false
  backup_retention_period     = 1
  skip_final_snapshot         = true
}

resource "aws_s3_bucket" "shares" {
  bucket        = "niletech-shares-${data.aws_caller_identity.current.account_id}"
  force_destroy = true
}

resource "aws_s3_bucket_versioning" "shares" {
  bucket = aws_s3_bucket.shares.id
  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "shares" {
  bucket = aws_s3_bucket.shares.id
  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "aws:kms"
    }
    bucket_key_enabled = true
  }
}

resource "aws_s3_bucket_public_access_block" "shares" {
  bucket                  = aws_s3_bucket.shares.id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}
