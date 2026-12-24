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
  bucket                  = aws_s3_bucket.this.bucket
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_versioning" "this" {
  bucket = aws_s3_bucket.this.bucket
  versioning_configuration {
    status = var.versioning_actif ? "Enabled" : "Suspended"
  }
}

data "aws_iam_policy_document" "politique_de_secu" {
  statement {
    effect    = "Deny"
    actions   = ["s3:*"]
    resources = ["${aws_s3_bucket.this.arn}/*", aws_s3_bucket.this.arn]
    principals {
      identifiers = ["*"]
      type        = "AWS"
    }
    condition {
      values   = ["false"]
      variable = "aws:SecureTransport"
      test     = "Bool"
    }
  }
}


resource "aws_s3_bucket_policy" "this" {
  bucket     = aws_s3_bucket.this.bucket
  policy     = data.aws_iam_policy_document.politique_de_secu.json
  depends_on = [aws_s3_bucket_public_access_block.this]
}

check "versioning_actif" {
  assert {
    condition     = aws_s3_bucket_versioning.this.versioning_configuration[0].status == "Enabled"
    error_message = "le versioning est desactive sur ce bucket : risque de pertes de donnees  "
  }
}
