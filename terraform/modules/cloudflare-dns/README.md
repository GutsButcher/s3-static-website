# Cloudflare DNS Module

This Terraform module manages DNS records in Cloudflare for the static website, including domain configuration and ACM certificate validation records.

## 🎯 Purpose

This module provisions:
- CNAME record pointing to CloudFront distribution
- ACM certificate validation DNS records
- Automatic DNS propagation
- TTL optimization for performance

## 🏗️ Architecture

```
┌──────────────────┐
│   Cloudflare     │
│   DNS Zone       │
└────────┬─────────┘
         │
    ┌────┴────┐
    │         │
┌───▼───┐ ┌──▼──────────────┐
│ CNAME │ │ Certificate     │
│Record │ │ Validation      │
│       │ │ Records (CNAME) │
└───┬───┘ └─────────────────┘
    │
    ▼
CloudFront
Distribution
```

## 📋 Usage

### Basic Usage

```hcl
module "cloudflare_dns" {
  source = "./cloudflare-dns"
  
  zone_id                = "your-cloudflare-zone-id"
  domain_name            = "example.com"
  subdomain              = "www"
  cloudfront_domain_name = "d1234567890.cloudfront.net"
  acm_certificate_arn    = aws_acm_certificate.cert.arn
}
```

### With Multiple Subdomains

```hcl
module "cloudflare_dns_www" {
  source = "./cloudflare-dns"
  
  zone_id                = var.cloudflare_zone_id
  domain_name            = "example.com"
  subdomain              = "www"
  cloudfront_domain_name = module.cloudfront.distribution_domain_name
  acm_certificate_arn    = aws_acm_certificate.cert.arn
}

module "cloudflare_dns_app" {
  source = "./cloudflare-dns"
  
  zone_id                = var.cloudflare_zone_id
  domain_name            = "example.com"
  subdomain              = "app"
  cloudfront_domain_name = module.cloudfront_app.distribution_domain_name
  acm_certificate_arn    = aws_acm_certificate.cert_app.arn
}
```

## 🔧 Configuration

### Prerequisites

1. **Cloudflare Account**
   - Active zone for your domain
   - API token with appropriate permissions

2. **API Token Permissions**
   ```
   Zone:Zone:Read
   Zone:DNS:Edit
   ```

3. **Environment Variable**
   ```bash
   export TF_VAR_cloudflare_api_token="your-api-token"
   ```

### Input Variables

| Variable | Description | Type | Default | Required |
|----------|-------------|------|---------|----------|
| `zone_id` | Cloudflare Zone ID | `string` | - | Yes |
| `domain_name` | Root domain name | `string` | - | Yes |
| `subdomain` | Subdomain for the website | `string` | - | Yes |
| `cloudfront_domain_name` | CloudFront distribution domain | `string` | - | Yes |
| `acm_certificate_arn` | ACM certificate ARN for validation | `string` | - | Yes |
| `ttl` | TTL for DNS records in seconds | `number` | `300` | No |
| `proxied` | Enable Cloudflare proxy | `bool` | `false` | No |

### Outputs

| Output | Description | Type |
|--------|-------------|------|
| `website_url` | Full URL of the website | `string` |
| `cname_record_id` | ID of the CNAME record | `string` |
| `validation_record_ids` | IDs of validation records | `list(string)` |

## 🚀 Features

### 1. CNAME Record for Website
```hcl
resource "cloudflare_record" "website" {
  zone_id = var.zone_id
  name    = var.subdomain
  type    = "CNAME"
  value   = var.cloudfront_domain_name
  ttl     = var.ttl
  proxied = false  # Must be false for CloudFront
}
```

### 2. ACM Certificate Validation
```hcl
# Automatic certificate validation via DNS
resource "cloudflare_record" "cert_validation" {
  for_each = {
    for dvo in aws_acm_certificate.cert.domain_validation_options : 
    dvo.domain_name => {
      name   = dvo.resource_record_name
      type   = dvo.resource_record_type
      value  = dvo.resource_record_value
    }
  }
  
  zone_id = var.zone_id
  name    = each.value.name
  type    = each.value.type
  value   = each.value.value
  ttl     = 60  # Low TTL for validation
}
```

### 3. TTL Optimization
- **Website CNAME**: 5 minutes (300s) default
- **Validation Records**: 1 minute (60s) for quick validation
- **Customizable**: Adjust based on change frequency

### 4. Cloudflare Proxy Support
```hcl
# When NOT using CloudFront (proxied = true)
# When using CloudFront (proxied = false)
proxied = false  # Required for external CDN
```

## 🛠️ Common Operations

### List DNS Records
```bash
# Using Cloudflare API
curl -X GET "https://api.cloudflare.com/client/v4/zones/${ZONE_ID}/dns_records" \
  -H "Authorization: Bearer ${CF_API_TOKEN}" \
  -H "Content-Type: application/json" | jq .

# Using Terraform
terraform state show module.cloudflare_dns.cloudflare_record.website
```

### Update DNS Record
```bash
# Change TTL
terraform apply -var="ttl=600"

# Force record refresh
terraform apply -replace="module.cloudflare_dns.cloudflare_record.website"
```

### Verify DNS Propagation
```bash
# Check DNS resolution
dig +short subdomain.example.com

# Check DNS propagation globally
curl "https://www.whatsmydns.net/api/details?server=8.8.8.8&type=CNAME&query=subdomain.example.com"

# Using nslookup
nslookup subdomain.example.com 1.1.1.1
```

## 🔒 Security Best Practices

### 1. API Token Security
```bash
# Never commit tokens
echo "cloudflare_api_token" >> .gitignore

# Use environment variables
export TF_VAR_cloudflare_api_token="your-token"

# Or use secure secret management
aws secretsmanager get-secret-value --secret-id cloudflare-token
```

### 2. Minimal Permissions
Create API token with only required permissions:
```
Account:
- None

Zone:
- Zone:Read
- DNS:Edit

Specific to: Include > Specific zone > example.com
```

### 3. DNSSEC (Optional)
```bash
# Enable DNSSEC in Cloudflare dashboard
# Then add DS records at registrar
```

## 🚨 Troubleshooting

### Issue: Certificate Validation Failing
**Solutions**:
1. Check validation records exist
   ```bash
   terraform state list | grep cert_validation
   ```

2. Verify DNS propagation
   ```bash
   dig _acme-challenge.subdomain.example.com CNAME
   ```

3. Wait for propagation (up to 48 hours)

### Issue: CNAME Record Not Resolving
**Solutions**:
1. Check Cloudflare proxy setting
   ```bash
   # Must be false for CloudFront
   terraform plan | grep proxied
   ```

2. Clear DNS cache
   ```bash
   # Windows
   ipconfig /flushdns
   
   # macOS
   sudo dscacheutil -flushcache
   
   # Linux
   sudo systemd-resolve --flush-caches
   ```

### Issue: API Token Errors
**Solutions**:
1. Verify token permissions
   ```bash
   curl -X GET "https://api.cloudflare.com/client/v4/user/tokens/verify" \
     -H "Authorization: Bearer ${CF_API_TOKEN}"
   ```

2. Check zone ID
   ```bash
   curl -X GET "https://api.cloudflare.com/client/v4/zones" \
     -H "Authorization: Bearer ${CF_API_TOKEN}" | jq .
   ```

## 💰 Cost Considerations

### Cloudflare Free Plan Includes:
- ✅ Unlimited DNS queries
- ✅ DDoS protection
- ✅ SSL certificates (when proxied)
- ✅ Basic analytics

### When Using CloudFront:
- Cloudflare proxy must be disabled
- CloudFront handles SSL and caching
- Cloudflare provides DNS only

## 📊 Monitoring

### DNS Analytics (Cloudflare Dashboard)
- Query volume
- Response codes
- Top queried records
- Geographic distribution

### Health Checks
```hcl
# Optional: Add health check monitoring
resource "cloudflare_healthcheck" "website" {
  zone_id = var.zone_id
  name    = "${var.subdomain} health check"
  
  address = "${var.subdomain}.${var.domain_name}"
  type    = "HTTPS"
  
  check_regions = ["NAM", "EUR", "APAC"]
  interval      = 60
  retries       = 2
  timeout       = 5
}
```

## 🔄 Maintenance

### Regular Tasks
1. **Review DNS Records**
   - Remove unused records
   - Update TTL values
   - Check for conflicts

2. **API Token Rotation**
   ```bash
   # Generate new token
   # Update environment variable
   # Test with terraform plan
   # Delete old token
   ```

3. **Monitor Changes**
   - Enable Cloudflare audit logs
   - Set up alerts for DNS changes
   - Review terraform plans carefully

### Backup DNS Configuration
```bash
# Export DNS records
terraform state pull > dns-backup.json

# Or use Cloudflare API
curl -X GET "https://api.cloudflare.com/client/v4/zones/${ZONE_ID}/dns_records/export" \
  -H "Authorization: Bearer ${CF_API_TOKEN}" > dns-export.txt
```

## 📚 Advanced Features

### Multiple Domains
```hcl
# Apex domain redirect
resource "cloudflare_record" "apex" {
  zone_id = var.zone_id
  name    = "@"
  type    = "CNAME"
  value   = var.cloudfront_domain_name
  proxied = false
}
```

### Page Rules (When Proxied)
```hcl
resource "cloudflare_page_rule" "redirect" {
  zone_id  = var.zone_id
  target   = "http://${var.subdomain}.${var.domain_name}/*"
  status   = "active"
  priority = 1
  
  actions {
    always_use_https = true
  }
}
```

### Rate Limiting
```hcl
resource "cloudflare_rate_limit" "api" {
  zone_id   = var.zone_id
  threshold = 50
  period    = 60
  
  match {
    request {
      url_pattern = "${var.subdomain}.${var.domain_name}/api/*"
    }
  }
}
```

## 📚 References

- [Cloudflare DNS Documentation](https://developers.cloudflare.com/dns/)
- [Cloudflare API Documentation](https://api.cloudflare.com/)
- [Terraform Cloudflare Provider](https://registry.terraform.io/providers/cloudflare/cloudflare/latest/docs)
- [DNS Record Types](https://www.cloudflare.com/learning/dns/dns-records/)
- [DNSSEC Guide](https://developers.cloudflare.com/dns/additional-options/dnssec/)