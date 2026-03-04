resource "aws_cloudfront_origin_access_control" "oac" {
  name = "cf-oac"
  description = "OAC for accessing S3 bucket"
  origin_access_control_origin_type = "s3"
  signing_behavior = "always"
  signing_protocol = "sigv4"
}

resource "aws_cloudfront_distribution" "s3_distribution" {
  depends_on = [ aws_acm_certificate_validation.ssl_validation ]

  origin {
    domain_name = aws_s3_bucket.resume_bucket.bucket_regional_domain_name
    origin_access_control_id = aws_cloudfront_origin_access_control.oac.id
    origin_id = "website-origin"
  }

  enabled = true
  default_root_object = "index.html"

  default_cache_behavior {
    target_origin_id = "website-origin"
    viewer_protocol_policy = "redirect-to-https"

    allowed_methods = ["GET","HEAD"]
    cached_methods = ["GET","HEAD"]

    forwarded_values {
      query_string = false
      cookies {
        forward = "none"
      }
    }
  }

  price_class = "PriceClass_All"

  aliases = ["kiddohr.online","www.kiddohr.online"]

  viewer_certificate {
    acm_certificate_arn = aws_acm_certificate.ssl_cert.arn
    ssl_support_method = "sni-only"
    minimum_protocol_version = "TLSv1.2_2019"
  }

  restrictions {
    geo_restriction {
      restriction_type = "none"
    }
  }
}

output "cf-domain" {
  description = "CF domain"
  value = aws_cloudfront_distribution.s3_distribution.domain_name
}