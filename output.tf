output "website_url" {
  description = "URL publica del sitio estatico en S3"
  value       = "http://${aws_s3_bucket_website_configuration.web_config.website_endpoint}"
}