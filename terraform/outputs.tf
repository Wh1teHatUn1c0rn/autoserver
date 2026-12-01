output "web_public_ip" {
  description = "Public IP of the web server."
  value       = aws_instance.web.public_ip
}

output "db_public_ip" {
  description = "Public IP of the database server (SSH from admin_cidr only)."
  value       = aws_instance.db.public_ip
}

output "secure_bucket" {
  description = "Name of the KMS-encrypted application bucket."
  value       = aws_s3_bucket.secure.bucket
}

output "kms_key_alias" {
  description = "Alias of the customer-managed KMS key."
  value       = aws_kms_alias.main.name
}

output "log_group" {
  description = "CloudWatch log group for the application."
  value       = aws_cloudwatch_log_group.app.name
}
