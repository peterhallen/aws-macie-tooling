# AWS Macie Automation Toolkit

A comprehensive set of scripts and templates for deploying, configuring, and testing AWS Macie across multiple AWS accounts. This toolkit provides both infrastructure-as-code and script-based approaches for sensitive data discovery and classification.

## 🚀 Quick Start

1. **Clone and setup**:
   ```bash
   git clone <repository-url>
   cd aws-macie-tooling
   chmod +x *.sh *.py
   ```

2. **Configure AWS CLI**:
   ```bash
   aws configure
   # or set environment variables: AWS_ACCESS_KEY_ID, AWS_SECRET_ACCESS_KEY, AWS_REGION
   ```

3. **Enable Macie and create test environment**:
   ```bash
   ./macie-setup.sh us-east-1
   ./generate-test-data.sh my-test-bucket us-east-1
   ./create-classification-job.sh my-test-bucket
   ```

## 📋 Features

- ✅ **Multi-account ready** - Works across any AWS account
- ✅ **Region flexible** - Deploy to any AWS region
- ✅ **Infrastructure as Code** - CloudFormation templates included
- ✅ **Test data generation** - Create realistic ePHI data for testing
- ✅ **Automated classification** - Script-driven job creation
- ✅ **Status monitoring** - Built-in status and reporting tools

## 🛠️ Tools Overview

### Core Scripts

| Script | Purpose | Usage |
|--------|---------|-------|
| `macie-setup.sh` | Enable Macie + create findings bucket | `./macie-setup.sh [region] [frequency]` |
| `create-classification-job.sh` | Create classification jobs | `./create-classification-job.sh <bucket> [job-name] [region]` |
| `macie-status.sh` | Display Macie status and jobs | `./macie-status.sh [region]` |

### Test Data Generators

| Script | Purpose | Data Types |
|--------|---------|------------|
| `generate-test-data.sh` | Basic ePHI test data | SSNs, phones, medical records |
| `generate-comprehensive-test-data.py` | Advanced test data | SSNs, credit cards, emails, addresses, clinical notes |

### Infrastructure as Code

| File | Purpose |
|------|---------|
| `macie-template.yaml` | CloudFormation template for complete Macie setup |

## 📖 Detailed Usage

### 1. Enable Macie

```bash
# Enable Macie with default settings (us-east-1, 15-minute findings)
./macie-setup.sh

# Enable in specific region with custom frequency
./macie-setup.sh eu-west-1 ONE_HOUR
```

**What it does:**
- Enables Amazon Macie service
- Creates secure S3 bucket for findings storage
- Configures bucket encryption and versioning
- Handles existing installations gracefully

### 2. Generate Test Data

```bash
# Basic test data (CSV, JSON, text files)
./generate-test-data.sh my-bucket us-east-1

# Comprehensive test data (50 patient records, multiple formats)
./generate-comprehensive-test-data.py my-bucket --region us-east-1
```

**Generated data includes:**
- Social Security Numbers (SSNs)
- Phone numbers and email addresses
- Credit card numbers
- Medical record numbers
- Patient names and addresses
- Clinical notes and medical records

### 3. Create Classification Jobs

```bash
# Create job with auto-generated name
./create-classification-job.sh my-bucket

# Create job with custom name and region
./create-classification-job.sh my-bucket "security-audit-2024" eu-west-1
```

### 4. Monitor Status

```bash
# Check Macie status and recent jobs
./macie-status.sh

# Check specific region
./macie-status.sh eu-west-1
```

### 5. CloudFormation Deployment

```bash
# Deploy complete Macie infrastructure
aws cloudformation deploy \
  --template-file macie-template.yaml \
  --stack-name macie-setup \
  --region us-east-1 \
  --parameter-overrides FindingPublishingFrequency=ONE_HOUR
```

## 🔒 Security Considerations

- **Test data only**: Generated data is fake and for testing purposes only
- **Bucket security**: Findings buckets are created with encryption and public access blocked
- **IAM permissions**: Ensure appropriate permissions for Macie, S3, and STS services
- **Data retention**: Consider lifecycle policies for findings data

## 📋 Prerequisites

- AWS CLI installed and configured
- Appropriate IAM permissions:
  - `macie2:*` (for Macie operations)
  - `s3:*` (for bucket operations)
  - `sts:GetCallerIdentity` (for account identification)
- Python 3 and boto3 (for comprehensive test data generator)
- Bash shell (for shell scripts)

## 🌍 Multi-Region Deployment

Deploy Macie across multiple regions:

```bash
regions=("us-east-1" "us-west-2" "eu-west-1")
for region in "${regions[@]}"; do
  ./macie-setup.sh $region
  echo "Macie enabled in $region"
done
```

## 📊 Expected Findings

After running classification jobs on test data, Macie will typically detect:

- **PII.SensitiveData.SSN** - Social Security Numbers
- **PII.SensitiveData.CreditCardNumber** - Credit card numbers  
- **PII.SensitiveData.PhoneNumber** - Phone numbers
- **PII.SensitiveData.EmailAddress** - Email addresses
- **Custom identifiers** - Medical record numbers and patient data

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Test with your AWS account
5. Submit a pull request

## 📄 License

This project is licensed under the MIT License - see the LICENSE file for details.

## ⚠️ Disclaimer

This toolkit is for educational and testing purposes. Always follow your organization's security policies and AWS best practices when handling sensitive data. The generated test data is fictional and should not be used in production environments.
