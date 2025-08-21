# Terraform Infrastructure

This directory contains the Infrastructure as Code (IaC) configuration for deploying a static website hosting solution on AWS with Cloudflare DNS management.

## 🎯 Purpose

This Terraform configuration automates the deployment of:
- **S3 bucket** for static website hosting with security best practices
- **CloudFront CDN** for global content delivery with HTTPS
- **ACM certificate** for SSL/TLS encryption
- **Cloudflare DNS** records for domain management

## 🏗️ Module Architecture

```
terraform/
├── s3-website/          # S3 bucket configuration module
│   ├── main.tf         # S3 bucket and policy resources
│   ├── variables.tf    # Module input variables
│   └── outputs.tf      # Module outputs
├── cloudfront/         # CloudFront CDN module
│   ├── main.tf         # Distribution and OAC configuration
│   ├── variables.tf    # Module input variables
│   └── outputs.tf      # Module outputs
├── cloudflare-dns/     # DNS management module
│   ├── main.tf         # DNS records and certificate validation
│   ├── variables.tf    # Module input variables
│   └── outputs.tf      # Module outputs
├── main.tf             # Root module orchestration
├── variables.tf        # Root input variables
├── outputs.tf          # Root outputs
└── terraform.tf        # Provider requirements
```

## 🚀 Getting Started

### Prerequisites

1. **Terraform** >= 1.0
2. **AWS CLI** configured with credentials
3. **Cloudflare API Token** with Zone:Edit permissions

### Required Permissions

#### AWS IAM Permissions
```json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Action": [
        "s3:*",
        "cloudfront:*",
        "acm:*",
        "route53:*"
      ],
      "Resource": "*"
    }
  ]
}
```

#### Cloudflare API Token Permissions
- Zone:Zone:Read
- Zone:DNS:Edit

## 📋 Usage

### 1. Initialize Terraform
```bash
terraform init
```

### 2. Configure Variables

Create a `terraform.tfvars` file:
```hcl
cloudflare_zone_id = "your-zone-id"
domain_name        = "gwynbliedd.com"
subdomain          = "s3bucket"
```

Or use environment variables:
```bash
export TF_VAR_cloudflare_zone_id="your-zone-id"
export TF_VAR_cloudflare_api_token="your-api-token"
```

### 3. Plan and Apply
```bash
# Review planned changes
terraform plan

# Apply infrastructure
terraform apply

# Or apply without confirmation prompt
terraform apply -auto-approve
```

## 🔧 Configuration

### Input Variables

| Variable | Description | Type | Default | Required |
|----------|-------------|------|---------|----------|
| `domain_name` | The root domain name | `string` | `"gwynbliedd.com"` | No |
| `subdomain` | The subdomain for the website | `string` | `"s3bucket"` | No |
| `aws_region` | AWS region for resources | `string` | `"us-east-1"` | No |
| `cloudflare_zone_id` | Cloudflare Zone ID | `string` | - | Yes |
| `cloudflare_api_token` | Cloudflare API Token | `string` | - | Yes (env var) |
| `project_name` | Project name for tagging | `string` | `"s3-static-website"` | No |
| `environment` | Environment name | `string` | `"production"` | No |

### Outputs

After successful deployment, Terraform provides:

```bash
# View all outputs
terraform output

# Specific outputs
terraform output s3_bucket_name
terraform output cloudfront_distribution_id
terraform output website_url
```

Key outputs:
- `s3_bucket_name` - Name of the S3 bucket
- `cloudfront_distribution_id` - CloudFront distribution ID
- `cloudfront_domain_name` - CloudFront distribution domain
- `website_url` - Full website URL
- `acm_certificate_arn` - ACM certificate ARN

## 🏃 Deployment Process

The deployment creates resources in this order:

1. **S3 Bucket** 
   - Creates bucket with website configuration
   - Enables versioning and encryption
   - Sets up bucket policy for CloudFront access

2. **ACM Certificate**
   - Requests SSL certificate for the domain
   - Creates DNS validation records in Cloudflare
   - Waits for validation completion

3. **CloudFront Distribution**
   - Creates Origin Access Control (OAC)
   - Configures distribution with S3 origin
   - Sets up custom domain and SSL certificate
   - Configures caching behaviors

4. **Cloudflare DNS**
   - Creates CNAME record pointing to CloudFront
   - Manages certificate validation records

## 📊 State Management

### Local State (Default)
```bash
# State files created
terraform.tfstate
terraform.tfstate.backup
```

### Remote State (Recommended for Teams)
```hcl
# backend.tf
terraform {
  backend "s3" {
    bucket = "my-terraform-state-bucket"
    key    = "s3-static-website/terraform.tfstate"
    region = "us-east-1"
  }
}
```

## 🔒 Security Considerations

1. **Sensitive Variables**
   - Never commit `terraform.tfvars` with sensitive data
   - Use environment variables for API tokens
   - Consider using AWS Secrets Manager

2. **State File Security**
   - Contains sensitive information
   - Use remote state with encryption
   - Restrict access to state files

3. **Least Privilege**
   - Use specific IAM policies
   - Rotate API tokens regularly
   - Audit terraform operations

## 🛠️ Common Operations

### Update Infrastructure
```bash
# Modify configuration files
terraform plan
terraform apply
```

### Import Existing Resources
```bash
# Import S3 bucket
terraform import module.s3_website.aws_s3_bucket.website bucket-name

# Import CloudFront distribution
terraform import module.cloudfront.aws_cloudfront_distribution.website E1234567890ABC
```

### Destroy Specific Resources
```bash
# Target specific module
terraform destroy -target=module.cloudflare_dns

# Destroy everything
terraform destroy
```

## 🚨 Troubleshooting

### Common Issues

1. **Certificate Validation Timeout**
   ```bash
   # Check certificate status
   aws acm describe-certificate --certificate-arn <arn>
   
   # Verify DNS records in Cloudflare
   ```

2. **CloudFront Access Denied**
   ```bash
   # Check S3 bucket policy
   aws s3api get-bucket-policy --bucket <bucket-name>
   
   # Verify OAC configuration
   ```

3. **Terraform State Lock**
   ```bash
   # Force unlock (use with caution)
   terraform force-unlock <lock-id>
   ```

### Debug Mode
```bash
# Enable detailed logging
export TF_LOG=DEBUG
terraform apply
```

## 📈 Cost Optimization

1. **Use Terraform Plan**
   - Always review resource changes
   - Estimate costs before applying

2. **Resource Tagging**
   - All resources tagged for cost tracking
   - Use AWS Cost Explorer with tags

3. **Cleanup Unused Resources**
   ```bash
   # List all resources
   terraform state list
   
   # Remove orphaned resources
   terraform state rm <resource>
   ```

## 🔄 Maintenance

### Regular Tasks

1. **Update Providers**
   ```bash
   terraform init -upgrade
   ```

2. **Validate Configuration**
   ```bash
   terraform validate
   terraform fmt -recursive
   ```

3. **Backup State**
   ```bash
   cp terraform.tfstate terraform.tfstate.backup-$(date +%Y%m%d)
   ```

## 📚 Module Documentation

For detailed information about each module:
- [S3 Website Module](./s3-website/README.md)
- [CloudFront Module](./cloudfront/README.md)
- [Cloudflare DNS Module](./cloudflare-dns/README.md)

## 🤝 Contributing

When modifying infrastructure:
1. Create feature branch
2. Test changes with `terraform plan`
3. Document any new variables or outputs
4. Update README if needed
5. Submit pull request with plan output