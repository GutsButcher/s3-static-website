variable "aws_region" {
  description = "AWS region for resources"
  type        = string
  default     = "us-east-1"
}

variable "domain_name" {
  description = "Root domain name (registered in CloudFlare)"
  type        = string
  default     = "gwynbliedd.com"
}

variable "subdomain" {
  description = "Full subdomain for the website"
  type        = string
  default     = "s3bucket.gwynbliedd.com"
}

variable "bucket_name" {
  description = "S3 bucket name for static website"
  type        = string
  default     = "s3bucket-gwynbliedd-com-static-site"
}

variable "cloudflare_api_token" {
  description = "CloudFlare API Token"
  type        = string
  sensitive   = true
}

variable "tags" {
  description = "Common tags to apply to all resources"
  type        = map(string)
  default = {
    Project     = "S3-Static-Website"
    Environment = "production"
    ManagedBy   = "Terraform"
  }
}