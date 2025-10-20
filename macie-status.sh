#!/bin/bash

# Check Macie Status and Jobs
# Usage: ./macie-status.sh [region]

REGION=${1:-us-east-1}

echo "=== Macie Status for Region: $REGION ==="

# Check Macie session
echo "Macie Session:"
aws macie2 get-macie-session --region $REGION --output table

echo -e "\n=== Recent Classification Jobs ==="
aws macie2 describe-classification-job \
    --region $REGION \
    --job-id $(aws macie2 list-classification-jobs --region $REGION --query 'items[0].jobId' --output text) \
    --output table 2>/dev/null || echo "No classification jobs found"

echo -e "\n=== Findings Summary ==="
aws macie2 get-finding-statistics \
    --region $REGION \
    --group-by type \
    --output table 2>/dev/null || echo "No findings available"
