#!/bin/bash

# Create Macie Classification Job
# Usage: ./create-classification-job.sh <bucket-name> [job-name] [region]

set -e

BUCKET_NAME=$1
JOB_NAME=${2:-"macie-job-$(date +%Y%m%d-%H%M%S)"}
REGION=${3:-us-east-1}

if [ -z "$BUCKET_NAME" ]; then
    echo "Usage: $0 <bucket-name> [job-name] [region]"
    exit 1
fi

echo "Creating Macie classification job for bucket: $BUCKET_NAME"

aws macie2 create-classification-job \
    --region $REGION \
    --job-type ONE_TIME \
    --name "$JOB_NAME" \
    --s3-job-definition '{
        "bucketDefinitions": [{
            "accountId": "'$(aws sts get-caller-identity --query Account --output text)'",
            "buckets": ["'$BUCKET_NAME'"]
        }]
    }' \
    --query 'jobId' \
    --output text

echo "✓ Classification job '$JOB_NAME' created successfully"
