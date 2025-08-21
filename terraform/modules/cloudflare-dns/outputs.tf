output "website_cname_record" {
  description = "CNAME record for the website"
  value       = cloudflare_record.website.hostname
}

output "cert_validation_records" {
  description = "Certificate validation record hostnames"
  value       = [for record in cloudflare_record.cert_validation : record.hostname]
}