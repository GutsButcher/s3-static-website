# S3 Static Website with CloudFront and Cloudflare

A production-ready infrastructure for hosting a React static website on AWS S3 with CloudFront CDN distribution and Cloudflare DNS management, fully automated using Terraform.

## 🎯 Project Purpose

This project demonstrates modern DevOps practices for deploying static websites with:
- **High Performance**: Global content delivery via CloudFront CDN
- **Security**: HTTPS enforcement, Origin Access Control, and secure S3 configuration
- **Scalability**: Serverless architecture that scales automatically
- **Cost Efficiency**: Pay-per-use model with optimized caching strategies
- **Infrastructure as Code**: Fully automated deployment using Terraform

## 🏗️ Architecture Overview

```
┌─────────────┐     ┌──────────────┐     ┌─────────────┐     ┌──────────┐
│  Cloudflare │────▶│  CloudFront  │────▶│  S3 Bucket  │     │   ACM    │
│     DNS     │     │     CDN      │     │  (Private)  │     │  (SSL)   │
└─────────────┘     └──────────────┘     └─────────────┘     └──────────┘
       │                    │                     │                  │
       │                    │                     │                  │
   DNS Records        Global Edge           Static Files        SSL Cert
   s3bucket.          Locations             index.html         Validation
   gwynbliedd.com                          error.html
```

## 📁 Project Structure

```
s3-static-website/
├── demo-app/               # React application
│   ├── public/            # Static assets
│   ├── src/               # React source code
│   └── package.json       # Node.js dependencies
├── terraform/             # Infrastructure as Code
│   ├── s3-website/        # S3 bucket module
│   ├── cloudfront/        # CloudFront CDN module
│   ├── cloudflare-dns/    # DNS management module
│   ├── main.tf            # Main Terraform configuration
│   ├── variables.tf       # Variable definitions
│   └── outputs.tf         # Output values
└── CLAUDE.md              # AI assistant guidance
```

## 🚀 Quick Start

### Prerequisites

- **AWS Account** with appropriate permissions
- **Cloudflare Account** with API token
- **Terraform** >= 1.0
- **Node.js** >= 14.x
- **AWS CLI** configured

### Environment Variables

```bash
export TF_VAR_cloudflare_api_token="your-cloudflare-api-token"
export AWS_PROFILE="your-aws-profile"  # or use AWS_ACCESS_KEY_ID and AWS_SECRET_ACCESS_KEY
```

### Deployment Steps

1. **Build the React Application**
   ```bash
   cd demo-app
   npm install
   npm run build
   ```

2. **Deploy Infrastructure**
   ```bash
   cd ../terraform
   terraform init
   terraform plan
   terraform apply
   ```

3. **Upload Website Files**
   ```bash
   aws s3 sync ../demo-app/build/ s3://s3bucket-gwynbliedd-com-static-site/ --delete
   ```

4. **Invalidate CloudFront Cache** (if updating content)
   ```bash
   aws cloudfront create-invalidation --distribution-id <distribution-id> --paths "/*"
   ```

## 🔧 Configuration

### Domain Configuration
- **Primary Domain**: `s3bucket.gwynbliedd.com`
- **S3 Bucket**: `s3bucket-gwynbliedd-com-static-site`
- **Region**: `us-east-1` (required for CloudFront ACM)

### Terraform Variables

| Variable | Description | Default |
|----------|-------------|---------|
| `domain_name` | The domain name for the website | `gwynbliedd.com` |
| `subdomain` | The subdomain for the website | `s3bucket` |
| `cloudflare_zone_id` | Cloudflare Zone ID | Required |
| `cloudflare_api_token` | Cloudflare API Token | Required (via env) |

## 📊 Key Features

### Security
- ✅ S3 bucket with blocked public access
- ✅ CloudFront Origin Access Control (OAC)
- ✅ HTTPS enforcement with ACM certificate
- ✅ Server-side encryption (AES256)

### Performance
- ✅ Global CDN with 200+ edge locations
- ✅ Optimized caching (1 year for static assets)
- ✅ Gzip compression enabled
- ✅ HTTP/2 support

### Reliability
- ✅ S3 versioning enabled
- ✅ CloudFront custom error pages
- ✅ SPA routing support (404 → index.html)
- ✅ Multi-region redundancy

## 🛠️ Development

### Local Development
```bash
cd demo-app
npm start  # Runs on http://localhost:3000
```

### Running Tests
```bash
cd demo-app
npm test
```

### Infrastructure Updates
```bash
cd terraform
terraform plan    # Review changes
terraform apply   # Apply changes
```

## 📝 Maintenance

### Viewing Infrastructure Outputs
```bash
cd terraform
terraform output
```

### Monitoring
- **CloudFront Metrics**: AWS Console → CloudFront → Monitoring
- **S3 Metrics**: AWS Console → S3 → Bucket → Metrics
- **Cloudflare Analytics**: Cloudflare Dashboard → Analytics

### Updating Content
1. Build new version: `npm run build`
2. Sync to S3: `aws s3 sync build/ s3://bucket-name/ --delete`
3. Invalidate cache: `aws cloudfront create-invalidation --distribution-id ID --paths "/*"`

## 💰 Cost Estimation

Monthly costs (approximate):
- **S3 Storage**: $0.023/GB
- **S3 Requests**: $0.0004 per 1,000 requests
- **CloudFront Transfer**: $0.085/GB (first 10TB)
- **CloudFront Requests**: $0.0075 per 10,000 HTTPS requests
- **Route 53**: $0.50/hosted zone + $0.40/million queries

*Actual costs depend on traffic and data transfer*

## 🚨 Troubleshooting

### Common Issues

1. **CloudFront Distribution Not Working**
   - Wait 15-20 minutes for full deployment
   - Check ACM certificate validation status
   - Verify S3 bucket policy allows CloudFront OAC

2. **DNS Not Resolving**
   - Confirm Cloudflare DNS records are created
   - Check ACM certificate validation records
   - Allow DNS propagation time (up to 48 hours)

3. **403 Forbidden Errors**
   - Verify CloudFront OAC configuration
   - Check S3 bucket policy
   - Ensure index.html exists in S3

## 🧹 Cleanup

To destroy all resources:
```bash
cd terraform
terraform destroy
```

**Note**: This will delete:
- S3 bucket and all contents
- CloudFront distribution
- ACM certificate
- Cloudflare DNS records

## 📚 Additional Resources

- [AWS S3 Static Website Hosting](https://docs.aws.amazon.com/AmazonS3/latest/userguide/WebsiteHosting.html)
- [CloudFront Best Practices](https://docs.aws.amazon.com/AmazonCloudFront/latest/DeveloperGuide/BestPractices.html)
- [Terraform AWS Provider](https://registry.terraform.io/providers/hashicorp/aws/latest)
- [Cloudflare Terraform Provider](https://registry.terraform.io/providers/cloudflare/cloudflare/latest)