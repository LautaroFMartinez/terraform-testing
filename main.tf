terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
  required_version = ">= 1.3.0"
}

provider "aws" {
  region = "us-east-1"
}

resource "aws_s3_bucket" "webApp" {
  bucket = "terraform-bucket-example-website-776823"
  tags = {
    Name        = "Terraform Web App Example Bucket"
    Description = "This bucket is created using Terraform for testing purposes. This bucket will contain a static web page and will be used to demonstrate how to manage AWS resources with Terraform."
    Environment = "Dev"
  }
}

resource "aws_s3_bucket_website_configuration" "web_config" {
  bucket = aws_s3_bucket.webApp.id

  index_document {
    suffix = "index.html"
  }

  error_document {
    key = "error.html"
  }
}

resource "aws_s3_bucket_public_access_block" "abrir_paso" {
  bucket = aws_s3_bucket.webApp.id

  block_public_policy     = false
  restrict_public_buckets = false
}

data "aws_iam_policy_document" "public_read_bucket" {
  statement {
    sid    = "PublicReadGetObject"
    effect = "Allow"

    principals {
      type        = "AWS"
      identifiers = ["*"]
    }

    actions = ["s3:GetObject"]

    resources = [
      "${aws_s3_bucket.webApp.arn}/*"
    ]
  }
}

resource "aws_s3_bucket_policy" "public_read_policy" {
  bucket = aws_s3_bucket.webApp.id
  policy = data.aws_iam_policy_document.public_read_bucket.json

  depends_on = [aws_s3_bucket_public_access_block.abrir_paso]
}

resource "aws_s3_object" "index_html" {
  bucket = aws_s3_bucket.webApp.id
  key    = "index.html"
  source = "${path.module}/index.html"
  content_type = "text/html"
}

resource "aws_s3_object" "error_html" {
  bucket = aws_s3_bucket.webApp.id
  key    = "error.html"
  source = "${path.module}/error.html"
  content_type = "text/html"
}