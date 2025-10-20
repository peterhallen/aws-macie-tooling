#!/bin/bash

# AWS Macie Setup Script
# Usage: ./macie-setup.sh [region] [finding-frequency]

set -e

REGION=${1:-us-east-1}
FINDING_FREQUENCY=${2:-FIFTEEN_MINUTES}

echo "Setting up AWS Macie in region: $REGION"

# Check if Macie is already enabled
if aws macie2 get-macie-session --region $REGION 2>/dev/null; then
    echo "✓ Macie is already enabled in $REGION"
else
    echo "Enabling Macie..."
    aws macie2 enable-macie --region $REGION \
        --finding-publishing-frequency $FINDING_FREQUENCY
    echo "✓ Macie enabled successfully"
fi

# Create S3 bucket for findings
BUCKET_NAME="macie-findings-$(aws sts get-caller-identity --query Account --output text)-$REGION"

if aws s3 ls "s3://$BUCKET_NAME" 2>/dev/null; then
    echo "✓ Findings bucket exists: $BUCKET_NAME"
else
    echo "Creating findings bucket: $BUCKET_NAME"
    if [ "$REGION" = "us-east-1" ]; then
        aws s3 mb "s3://$BUCKET_NAME" --region $REGION
    else
        aws s3 mb "s3://$BUCKET_NAME" --region $REGION --create-bucket-configuration LocationConstraint=$REGION
    fi
    
    aws s3api put-bucket-versioning --bucket $BUCKET_NAME --versioning-configuration Status=Enabled
    aws s3api put-bucket-encryption --bucket $BUCKET_NAME \
        --server-side-encryption-configuration '{
            "Rules": [{
                "ApplyServerSideEncryptionByDefault": {
                    "SSEAlgorithm": "AES256"
                }
            }]
        }'
    echo "✓ Findings bucket created"
fi

echo "Macie setup completed for region: $REGION"
