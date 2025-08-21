# S3 Website Module

This Terraform module creates and configures an S3 bucket optimized for static website hosting with security best practices.

## 🎯 Purpose

This module provisions:
- S3 bucket with website hosting configuration
- Bucket versioning for file history
- Server-side encryption (AES256)
- Bucket policy for CloudFront Origin Access Control
- Public access restrictions for security

## 🏗️ Architecture

```
┌─────────────────────┐
│   S3 Bucket         │
│                     │
│ ✓ Website Config    │
│ ✓ Versioning        │
│ ✓ Encryption        │
│ ✓ OAC Policy        │
│ ✓ Public Block      │
└─────────────────────┘
         │
         ▼
   Static Files
   - index.html
   - error.html
   - /static/*
```

## 📋 Usage

### Basic Usage

```hcl
module "s3_website" {
  source = "./s3-website"
  
  bucket_name = "my-static-website-bucket"
  environment = "production"
  project     = "my-project"
}
```

### With CloudFront OAC

```hcl
module "s3_website" {
  source = "./s3-website"
  
  bucket_name            = "my-static-website-bucket"
  cloudfront_oac_arn     = aws_cloudfront_origin_access_control.oac.arn
  cloudfront_distribution_arn = aws_cloudfront_distribution.website.arn
  environment            = "production"
  project                = "my-project"
}
```

## 🔧 Configuration

### Input Variables

| Variable | Description | Type | Default | Required |
|----------|-------------|------|---------|----------|
| `bucket_name` | Name of the S3 bucket | `string` | - | Yes |
| `environment` | Environment name for tagging | `string` | - | Yes |
| `project` | Project name for tagging | `string` | - | Yes |
| `cloudfront_oac_arn` | CloudFront OAC ARN for bucket policy | `string` | `""` | No |
| `cloudfront_distribution_arn` | CloudFront distribution ARN | `string` | `""` | No |
| `index_document` | Index document for website | `string` | `"index.html"` | No |
| `error_document` | Error document for website | `string` | `"error.html"` | No |
| `versioning_enabled` | Enable bucket versioning | `bool` | `true` | No |

### Outputs

| Output | Description | Type |
|--------|-------------|------|
| `bucket_id` | The name of the bucket | `string` |
| `bucket_arn` | The ARN of the bucket | `string` |
| `bucket_regional_domain_name` | The bucket's regional domain name | `string` |
| `website_endpoint` | The website endpoint URL | `string` |

## 🚀 Features

### 1. Website Configuration
```hcl
website {
  index_document = "index.html"
  error_document = "error.html"
}
```
- Serves `index.html` as default page
- Custom error page for 4xx errors
- Supports subdirectory index files

### 2. Versioning
```hcl
versioning {
  enabled = true
}
```
- Maintains file version history
- Enables recovery from accidental deletion
- Useful for rollback scenarios

### 3. Encryption
```hcl
server_side_encryption_configuration {
  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}
```
- Automatic encryption at rest
- AES256 encryption algorithm
- No performance impact

### 4. Public Access Block
```hcl
block_public_acls       = true
block_public_policy     = true
ignore_public_acls      = true
restrict_public_buckets = true
```
- Prevents accidental public exposure
- Forces access through CloudFront only
- Security best practice

### 5. Bucket Policy for CloudFront
```json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Sid": "AllowCloudFrontServicePrincipal",
      "Effect": "Allow",
      "Principal": {
        "Service": "cloudfront.amazonaws.com"
      },
      "Action": "s3:GetObject",
      "Resource": "arn:aws:s3:::bucket-name/*",
      "Condition": {
        "StringEquals": {
          "AWS:SourceArn": "cloudfront-distribution-arn"
        }
      }
    }
  ]
}
```

## 🛠️ Common Operations

### Upload Website Files
```bash
# Upload all files
aws s3 sync ./build/ s3://bucket-name/ --delete

# Upload specific file types
aws s3 sync ./build/ s3://bucket-name/ \
  --exclude "*" \
  --include "*.html" \
  --include "*.css" \
  --include "*.js"

# Set cache headers for static assets
aws s3 sync ./build/static/ s3://bucket-name/static/ \
  --cache-control "max-age=31536000"
```

### Manage Versions
```bash
# List all versions
aws s3api list-object-versions --bucket bucket-name

# Delete specific version
aws s3api delete-object \
  --bucket bucket-name \
  --key file.html \
  --version-id "version-id"

# Restore previous version
aws s3api copy-object \
  --bucket bucket-name \
  --copy-source bucket-name/file.html?versionId=old-version-id \
  --key file.html
```

### Monitor Bucket
```bash
# Get bucket size
aws s3 ls s3://bucket-name/ --recursive --summarize

# Check bucket metrics
aws cloudwatch get-metric-statistics \
  --namespace AWS/S3 \
  --metric-name BucketSizeBytes \
  --dimensions Name=BucketName,Value=bucket-name \
  --start-time 2024-01-01T00:00:00Z \
  --end-time 2024-01-02T00:00:00Z \
  --period 86400 \
  --statistics Average
```

## 🔒 Security Best Practices

### 1. Access Control
- ✅ Public access blocked by default
- ✅ Access only through CloudFront OAC
- ✅ No direct S3 URLs exposed

### 2. Encryption
- ✅ Server-side encryption enabled
- ✅ Encryption in transit via HTTPS
- ✅ No key management required

### 3. Versioning
- ✅ Protects against accidental deletion
- ✅ Audit trail of changes
- ✅ Easy rollback capability

### 4. Logging (Optional)
```hcl
logging {
  target_bucket = "my-log-bucket"
  target_prefix = "s3-access-logs/"
}
```

## 🚨 Troubleshooting

### Issue: 403 Forbidden from CloudFront
**Solution**: Verify bucket policy includes CloudFront OAC ARN
```bash
aws s3api get-bucket-policy --bucket bucket-name | jq .
```

### Issue: Website Not Loading
**Solution**: Check index.html exists
```bash
aws s3 ls s3://bucket-name/index.html
```

### Issue: Old Content Showing
**Solution**: Clear CloudFront cache
```bash
aws cloudfront create-invalidation \
  --distribution-id ABCDEF \
  --paths "/*"
```

## 💰 Cost Optimization

### Storage Classes
```hcl
# For infrequently accessed files
lifecycle_rule {
  enabled = true
  
  transition {
    days          = 30
    storage_class = "STANDARD_IA"
  }
  
  transition {
    days          = 90
    storage_class = "GLACIER"
  }
}
```

### Cleanup Old Versions
```hcl
lifecycle_rule {
  enabled = true
  
  noncurrent_version_expiration {
    days = 30
  }
}
```

## 📊 Monitoring

### CloudWatch Metrics
- **BucketSizeBytes**: Total size of objects
- **NumberOfObjects**: Total object count
- **AllRequests**: Request count
- **4xxErrors**: Client error count
- **5xxErrors**: Server error count

### Cost Tracking
All resources are tagged with:
- `Environment`: Deployment environment
- `Project`: Project name
- `ManagedBy`: "Terraform"

## 🔄 Maintenance

### Regular Tasks
1. Review and clean up old versions
2. Monitor storage costs
3. Audit access logs (if enabled)
4. Update bucket policies as needed

### Health Checks
```bash
# Verify bucket exists and is accessible
aws s3api head-bucket --bucket bucket-name

# Check bucket website configuration
aws s3api get-bucket-website --bucket bucket-name

# Verify encryption is enabled
aws s3api get-bucket-encryption --bucket bucket-name
```

## 📚 References

- [S3 Static Website Hosting](https://docs.aws.amazon.com/AmazonS3/latest/userguide/WebsiteHosting.html)
- [S3 Security Best Practices](https://docs.aws.amazon.com/AmazonS3/latest/userguide/security-best-practices.html)
- [CloudFront Origin Access Control](https://docs.aws.amazon.com/AmazonCloudFront/latest/DeveloperGuide/private-content-restricting-access-to-s3.html)