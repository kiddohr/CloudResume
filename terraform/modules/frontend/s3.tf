resource "aws_s3_bucket" "resume_bucket" {
  bucket = "resume"

  tags = {
    Name = "CloudResume"
  }
}

resource "aws_s3_bucket_website_configuration" "website_config" {
  bucket = aws_s3_bucket.resume_bucket.id

  index_document {
    suffix = "index.html"
  }
}

resource "aws_s3_bucket_versioning" "bucket_versioning" {
  bucket = aws_s3_bucket.resume_bucket.id
  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_policy" "bucket_policy" {
  bucket = aws_s3_bucket.resume_bucket.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
        {
            Effect = "Allow"
            Principal = {
                "Service": "cloudfront.amazonaws.com"
            }
            Action = "s3:GetObject"
            Resource = "${aws_s3_bucket.website_bucket.arn}/*"
            Condition = {
                StringEquals = {
                    "AWS:SourceArn" =  aws_cloudfront_distribution.s3_distribution.arn
                }
            }
        }
    ]
  })
}

resource "aws_s3_object" "index_html" {
  bucket = aws_s3_bucket.resume_bucket.id
  key = "index.html"
  source = "${path.root}/../frontend/index.html"
  content_type = "text/html"
}

resource "aws_s3_object" "index_css" {
  bucket = aws_s3_bucket.resume_bucket.id
  key = "styles.css"
  source = "${path.root}/../frontend/styles.css"
  content_type = "text/css"
}

resource "aws_s3_object" "index-js" {
  bucket = aws_s3_bucket.resume_bucket.id
  key = "script.js"
  source = "${path.root}/../frontend/script.js"
  content_type = "application/javascript"
}