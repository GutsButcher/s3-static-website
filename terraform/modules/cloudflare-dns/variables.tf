variable "zone_id" {
  description = "CloudFlare Zone ID"
  type        = string
}

variable "domain_name" {
  description = "Root domain name"
  type        = string
}

variable "subdomain" {
  description = "Full subdomain for the website"
  type        = string
}

variable "cloudfront_domain_name" {
  description = "CloudFront distribution domain name"
  type        = string
}

variable "certificate_validation_records" {
  description = "Certificate validation records from ACM"
  type = map(object({
    name   = string
    record = string
    type   = string
  }))
}