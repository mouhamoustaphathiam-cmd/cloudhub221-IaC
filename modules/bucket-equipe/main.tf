resource "aws_s3_bucket" "this" {
  bucket = var.nom
  tags   = merge({ Environnement = var.environnement }, var.tags)
  lifecycle {
    prevent_destroy = true
    ignore_changes  = [tags]
  }
}

resource "aws_s3_bucket_lifecycle_configuration" "this" {
  bucket = aws_s3_bucket.this.bucket
  rule {
    id     = "retention-des-donnees "
    status = "Enabled"
    filter {}
    expiration {
      days = var.retention_jours
    }
  }
}

resource "aws_s3_bucket_public_access_block" "this" {
  bucket              = aws_s3_bucket.this.bucket
  block_public_acls   = true
  block_public_policy = true

  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_versioning" "this" {
  bucket = aws_s3_bucket.this.bucket
  versioning_configuration {
    status = var.versioning_actif ? "Enabled" : "Suspended"
  }
}