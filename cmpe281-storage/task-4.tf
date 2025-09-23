



resource "aws_s3_bucket_versioning" "versioning" {
  bucket = aws_s3_bucket.portfolio_bucket.id
  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_object_lock_configuration" "object_lock" {
  bucket = aws_s3_bucket.portfolio_bucket.id

  rule {
    default_retention {
      mode = "GOVERNANCE"
      days = 15
    }
  }
}