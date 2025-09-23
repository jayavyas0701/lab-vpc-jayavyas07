terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      #version = "~> 5.46.0"
    }
  }

  required_version = ">= 1.2.0"
}

provider "aws" {
  region  = "us-west-1"
}


locals {
content_map_type = {
  css         = "text/css"
  html        = "text/html"
  ico         = "image/x-icon"
  png         = "image/png"
  svg         = "image/svg+xml"
  webmanifest = "application/manifest+json"
  xml         = "application/xml"
  }
}


# TODO: Define the values for these resources below. Look at README for links to read.

resource "aws_s3_bucket" "portfolio_bucket" {


  bucket = "jayavyas07"

  tags = {
    Name        = "My bucket"
    Environment = "Dev"
  }
}

resource "aws_s3_object" "template_files" {
for_each =fileset("/Users/jayajha/lab-storage-jayavyas07/s3-template/","**/**" )
  bucket = aws_s3_bucket.portfolio_bucket.bucket
  key    = each.value
 # source = "${path.module}/s3-template/$(each.value)"

  source = "/Users/jayajha/lab-storage-jayavyas07/s3-template/${each.value}"
  # The filemd5() function is available in Terraform 0.11.12 and later
  # For Terraform 0.11.11 and earlier, use the md5() function and the file() function:
  # etag = "${md5(file("path/to/file"))}"
 # etag = filemd5("${path.module}/s3-template/$(each.value)")
  etag = filemd5("/Users/jayajha/lab-storage-jayavyas07/s3-template/${each.value}")
  #etag = filemd5("$(path.module)/s3-template/$(each.value)")
 // content_type = lookup(local.content_map_type, reverse(split(".", "${(path.module)}/s3-template/${(each.value)}"))[0], "text/plain")
  content_type = lookup(local.content_map_type, reverse(split(".", "/Users/jayajha/lab-storage-jayavyas07/s3-template/${each.value}"))[0], "text/plain")

}
