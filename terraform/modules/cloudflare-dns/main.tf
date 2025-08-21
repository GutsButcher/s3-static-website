terraform {
  required_providers {
    cloudflare = {
      source  = "cloudflare/cloudflare"
      version = "~> 4.0"
    }
  }
}

# CloudFlare DNS records for ACM certificate validation
resource "cloudflare_record" "cert_validation" {
  for_each = var.certificate_validation_records

  zone_id = var.zone_id
  name    = trimsuffix(each.value.name, ".${var.domain_name}.")
  value   = trimsuffix(each.value.record, ".")
  type    = each.value.type
  ttl     = 60
  
  comment = "SSL certificate validation for ${var.subdomain}"
}

# CloudFlare DNS record pointing to CloudFront
resource "cloudflare_record" "website" {
  zone_id = var.zone_id
  name    = trimsuffix(var.subdomain, ".${var.domain_name}")
  value   = var.cloudfront_domain_name
  type    = "CNAME"
  ttl     = 300
  proxied = false
  
  comment = "CloudFront distribution for ${var.subdomain}"
}