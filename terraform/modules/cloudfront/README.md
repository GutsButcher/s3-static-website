# CloudFront Module

This Terraform module creates and configures an AWS CloudFront distribution for serving static websites with global CDN capabilities, HTTPS support, and optimized caching.

## 🎯 Purpose

This module provisions:
- CloudFront distribution with S3 origin
- Origin Access Control (OAC) for secure S3 access
- ACM SSL/TLS certificate for HTTPS
- Custom domain configuration
- Optimized caching behaviors
- SPA (Single Page Application) support

## 🏗️ Architecture

```
                    ┌─────────────────┐
                    │   CloudFront    │
                    │  Distribution   │
                    └────────┬────────┘
                             │
        ┌────────────────────┼────────────────────┐
        │                    │                    │
   ┌────▼────┐         ┌────▼────┐         ┌────▼────┐
   │  Edge   │         │  Edge   │         │  Edge   │
   │Location │         │Location │         │Location │
   │  (US)   │         │  (EU)   │         │  (Asia) │
   └─────────┘         └─────────┘         └─────────┘
        │                    │                    │
        └────────────────────┼────────────────────┘
                             │
                    ┌────────▼────────┐
                    │   S3 Origin     │
                    │  (OAC Secured)  │
                    └─────────────────┘
```

## 📋 Usage

### Basic Usage

```hcl
module "cloudfront" {
  source = "./cloudfront"
  
  domain_name        = "example.com"
  subdomain          = "www"
  s3_bucket_name     = "my-static-website-bucket"
  s3_domain_name     = "my-static-website-bucket.s3.amazonaws.com"
  acm_certificate_arn = aws_acm_certificate.cert.arn
  
  environment = "production"
  project     = "my-project"
}
```

### With Custom Cache Behaviors

```hcl
module "cloudfront" {
  source = "./cloudfront"
  
  domain_name         = "example.com"
  subdomain           = "app"
  s3_bucket_name      = module.s3_website.bucket_id
  s3_domain_name      = module.s3_website.bucket_regional_domain_name
  acm_certificate_arn = aws_acm_certificate_validation.cert.certificate_arn
  
  # Custom cache settings
  default_ttl = 3600  # 1 hour
  max_ttl     = 86400 # 24 hours
  
  environment = "production"
  project     = "my-app"
}
```

## 🔧 Configuration

### Input Variables

| Variable | Description | Type | Default | Required |
|----------|-------------|------|---------|----------|
| `domain_name` | Root domain name | `string` | - | Yes |
| `subdomain` | Subdomain for the website | `string` | - | Yes |
| `s3_bucket_name` | Name of the S3 bucket | `string` | - | Yes |
| `s3_domain_name` | S3 bucket regional domain name | `string` | - | Yes |
| `acm_certificate_arn` | ACM certificate ARN | `string` | - | Yes |
| `environment` | Environment name for tagging | `string` | - | Yes |
| `project` | Project name for tagging | `string` | - | Yes |
| `default_ttl` | Default cache TTL in seconds | `number` | `3600` | No |
| `max_ttl` | Maximum cache TTL in seconds | `number` | `86400` | No |
| `price_class` | CloudFront price class | `string` | `"PriceClass_100"` | No |

### Outputs

| Output | Description | Type |
|--------|-------------|------|
| `distribution_id` | CloudFront distribution ID | `string` |
| `distribution_arn` | CloudFront distribution ARN | `string` |
| `distribution_domain_name` | CloudFront domain name | `string` |
| `oac_id` | Origin Access Control ID | `string` |
| `oac_arn` | Origin Access Control ARN | `string` |

## 🚀 Features

### 1. Origin Access Control (OAC)
```hcl
origin_access_control {
  origin_access_control_origin_type = "s3"
  signing_behavior                  = "always"
  signing_protocol                  = "sigv4"
}
```
- Modern replacement for OAI
- Enhanced security with SigV4
- Automatic request signing

### 2. Custom Domain & SSL
```hcl
aliases = ["subdomain.domain.com"]

viewer_certificate {
  acm_certificate_arn = var.acm_certificate_arn
  ssl_support_method  = "sni-only"
}
```
- Custom domain support
- Free SSL/TLS via ACM
- SNI for modern browsers

### 3. Caching Behaviors

#### Default Behavior (HTML/Dynamic)
```hcl
default_cache_behavior {
  target_origin_id = "S3-Origin"
  
  default_ttl = 3600  # 1 hour
  min_ttl     = 0
  max_ttl     = 86400 # 24 hours
}
```

#### Static Assets Behavior
```hcl
ordered_cache_behavior {
  path_pattern = "/static/*"
  
  default_ttl = 31536000  # 1 year
  min_ttl     = 31536000
  max_ttl     = 31536000
}
```

### 4. SPA Support
```hcl
custom_error_response {
  error_code         = 404
  response_code      = 200
  response_page_path = "/index.html"
}
```
- Routes all 404s to index.html
- Enables client-side routing
- Maintains clean URLs

### 5. Security Headers
```hcl
response_headers_policy_id = aws_cloudfront_response_headers_policy.security.id

# Security headers policy includes:
# - X-Content-Type-Options: nosniff
# - X-Frame-Options: DENY
# - Strict-Transport-Security
# - Referrer-Policy
```

## 🛠️ Common Operations

### Cache Invalidation
```bash
# Invalidate all files
aws cloudfront create-invalidation \
  --distribution-id ABCDEFG \
  --paths "/*"

# Invalidate specific paths
aws cloudfront create-invalidation \
  --distribution-id ABCDEFG \
  --paths "/index.html" "/static/css/*"

# Check invalidation status
aws cloudfront get-invalidation \
  --distribution-id ABCDEFG \
  --id I1234567890ABC
```

### Update Distribution
```bash
# Get current config
aws cloudfront get-distribution-config \
  --id ABCDEFG > dist-config.json

# Update and apply
aws cloudfront update-distribution \
  --id ABCDEFG \
  --distribution-config file://dist-config.json \
  --if-match ETAG
```

### Monitor Performance
```bash
# Get distribution metrics
aws cloudwatch get-metric-statistics \
  --namespace AWS/CloudFront \
  --metric-name Requests \
  --dimensions Name=DistributionId,Value=ABCDEFG \
  --start-time 2024-01-01T00:00:00Z \
  --end-time 2024-01-02T00:00:00Z \
  --period 3600 \
  --statistics Sum
```

## 🔒 Security Best Practices

### 1. Origin Access Control
- ✅ Uses modern OAC instead of OAI
- ✅ SigV4 request signing
- ✅ Prevents direct S3 access

### 2. HTTPS Enforcement
```hcl
viewer_protocol_policy = "redirect-to-https"
```
- ✅ Automatic HTTP to HTTPS redirect
- ✅ TLS 1.2 minimum
- ✅ Strong cipher suites

### 3. Security Headers
- ✅ Prevents clickjacking (X-Frame-Options)
- ✅ Prevents MIME sniffing
- ✅ Enforces HTTPS (HSTS)
- ✅ Controls referrer information

### 4. Geographic Restrictions (Optional)
```hcl
restrictions {
  geo_restriction {
    restriction_type = "whitelist"
    locations        = ["US", "CA", "GB", "DE"]
  }
}
```

## 🚨 Troubleshooting

### Issue: 403 Forbidden
**Causes & Solutions**:
1. OAC not properly configured
   ```bash
   # Verify OAC is attached
   aws cloudfront get-distribution --id ABCDEFG | jq '.Distribution.Origins'
   ```

2. S3 bucket policy missing
   ```bash
   # Check bucket policy includes CloudFront
   aws s3api get-bucket-policy --bucket bucket-name
   ```

### Issue: SSL Certificate Error
**Solution**: Ensure certificate is in us-east-1
```bash
# List certificates in us-east-1
aws acm list-certificates --region us-east-1
```

### Issue: Slow Performance
**Solutions**:
1. Check cache hit ratio
   ```bash
   # CloudWatch metric for cache hits
   aws cloudwatch get-metric-statistics \
     --namespace AWS/CloudFront \
     --metric-name CacheHitRate \
     --dimensions Name=DistributionId,Value=ABCDEFG
   ```

2. Optimize cache headers
   ```bash
   # Add cache headers during upload
   aws s3 cp file.js s3://bucket/file.js \
     --cache-control "max-age=31536000"
   ```

## 💰 Cost Optimization

### 1. Price Classes
```hcl
# All edge locations (highest cost)
price_class = "PriceClass_All"

# US, Canada, Europe (medium cost)
price_class = "PriceClass_100"

# US and Canada only (lowest cost)
price_class = "PriceClass_100"
```

### 2. Compression
```hcl
compress = true  # Reduces bandwidth costs
```

### 3. Cache Optimization
- Longer TTLs = fewer origin requests
- Proper cache headers reduce costs
- Use versioned filenames for static assets

## 📊 Monitoring

### Key Metrics
- **Requests**: Total request count
- **BytesDownloaded**: Data transfer
- **CacheHitRate**: Cache efficiency
- **OriginLatency**: Origin response time
- **4xxErrorRate**: Client errors
- **5xxErrorRate**: Server errors

### CloudWatch Alarms
```hcl
# High error rate alarm
resource "aws_cloudwatch_metric_alarm" "high_4xx_errors" {
  alarm_name          = "cloudfront-high-4xx-errors"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = "2"
  metric_name         = "4xxErrorRate"
  namespace           = "AWS/CloudFront"
  period              = "300"
  statistic           = "Average"
  threshold           = "5"
  
  dimensions = {
    DistributionId = aws_cloudfront_distribution.website.id
  }
}
```

## 🔄 Maintenance

### Regular Tasks
1. **Review Cache Performance**
   - Monitor hit ratio
   - Adjust TTL values
   - Optimize cache behaviors

2. **Security Updates**
   - Review security headers
   - Update TLS policies
   - Check for vulnerabilities

3. **Cost Review**
   - Analyze data transfer costs
   - Review price class settings
   - Optimize compression

### Distribution Updates
```bash
# Enable/disable distribution
aws cloudfront update-distribution \
  --id ABCDEFG \
  --enabled false

# Wait for deployment
aws cloudfront wait distribution-deployed \
  --id ABCDEFG
```

## 📚 Advanced Features

### Lambda@Edge Integration
```hcl
lambda_function_association {
  event_type   = "viewer-request"
  lambda_arn   = aws_lambda_function.edge.qualified_arn
  include_body = false
}
```

### Custom Error Pages
```hcl
custom_error_response {
  error_code            = 500
  response_code         = 500
  response_page_path    = "/error-500.html"
  error_caching_min_ttl = 60
}
```

### Logging
```hcl
logging_config {
  bucket          = "my-cloudfront-logs.s3.amazonaws.com"
  prefix          = "cloudfront/"
  include_cookies = false
}
```

## 📚 References

- [CloudFront Best Practices](https://docs.aws.amazon.com/AmazonCloudFront/latest/DeveloperGuide/BestPractices.html)
- [Origin Access Control](https://docs.aws.amazon.com/AmazonCloudFront/latest/DeveloperGuide/private-content-restricting-access-to-s3.html)
- [CloudFront Pricing](https://aws.amazon.com/cloudfront/pricing/)
- [Cache Behavior Settings](https://docs.aws.amazon.com/AmazonCloudFront/latest/DeveloperGuide/distribution-web-values-specify.html#DownloadDistValuesCacheBehavior)