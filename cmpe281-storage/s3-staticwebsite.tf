resource "aws_s3_bucket_website_configuration" "website-config" {
   # TODO: Look up aws_s3_bucket_website_configuration resource in
   # terraform and fill out this resource with the correct values


    bucket = aws_s3_bucket.portfolio_bucket.id

    index_document {
      suffix = "index.html"
    }

    error_document {
      key = "error.html"
    }

    routing_rule {
      condition {
        key_prefix_equals = "docs/"
      }
      redirect {
        replace_key_prefix_with = "documents/"
      }
    }
  }


output "endpoint" {
  value = aws_s3_bucket_website_configuration.website-config.website_endpoint
}