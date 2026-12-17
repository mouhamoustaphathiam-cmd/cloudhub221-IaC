resource "aws_s3_bucket" "this" {
  bucket = var.nom
  tags   = merge({ environnement = "dev" }, var.tags)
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