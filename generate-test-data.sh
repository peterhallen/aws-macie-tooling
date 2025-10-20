#!/bin/bash

# Generate dummy ePHI data for Macie testing
# Usage: ./generate-test-data.sh <bucket-name> [region]

set -e

BUCKET_NAME=$1
REGION=${2:-us-east-1}

if [ -z "$BUCKET_NAME" ]; then
    echo "Usage: $0 <bucket-name> [region]"
    exit 1
fi

echo "Generating test ePHI data for bucket: $BUCKET_NAME"

# Create temporary directory
TEMP_DIR=$(mktemp -d)
cd "$TEMP_DIR"

# Generate patient records CSV
cat > patient_records.csv << 'EOF'
PatientID,FirstName,LastName,DOB,SSN,Phone,Email,Address,MedicalRecordNumber
P001,John,Smith,1985-03-15,123-45-6789,(555) 123-4567,john.smith@email.com,"123 Main St, Anytown, ST 12345",MRN-001234
P002,Jane,Doe,1990-07-22,987-65-4321,(555) 987-6543,jane.doe@email.com,"456 Oak Ave, Somewhere, ST 67890",MRN-005678
P003,Michael,Johnson,1978-11-08,456-78-9012,(555) 456-7890,m.johnson@email.com,"789 Pine Rd, Elsewhere, ST 11111",MRN-009012
P004,Sarah,Williams,1992-02-14,321-54-9876,(555) 321-5498,s.williams@email.com,"321 Elm St, Nowhere, ST 22222",MRN-003456
EOF

# Generate insurance claims JSON
cat > insurance_claims.json << 'EOF'
[
  {
    "claimId": "CLM-2024-001",
    "patientSSN": "123-45-6789",
    "patientName": "John Smith",
    "dateOfService": "2024-01-15",
    "diagnosis": "Hypertension",
    "amount": 250.00,
    "insuranceId": "INS-ABC123"
  },
  {
    "claimId": "CLM-2024-002", 
    "patientSSN": "987-65-4321",
    "patientName": "Jane Doe",
    "dateOfService": "2024-02-20",
    "diagnosis": "Diabetes Type 2",
    "amount": 450.00,
    "insuranceId": "INS-XYZ789"
  }
]
EOF

# Generate medical notes text file
cat > medical_notes.txt << 'EOF'
Patient: John Smith
SSN: 123-45-6789
DOB: 03/15/1985
Phone: (555) 123-4567

Visit Date: 01/15/2024
Chief Complaint: Routine checkup
Blood Pressure: 140/90
Diagnosis: Hypertension
Prescription: Lisinopril 10mg daily

---

Patient: Jane Doe  
SSN: 987-65-4321
DOB: 07/22/1990
Phone: (555) 987-6543

Visit Date: 02/20/2024
Chief Complaint: Diabetes management
A1C: 8.2%
Diagnosis: Diabetes Type 2, uncontrolled
Prescription: Metformin 500mg twice daily
EOF

# Upload files to S3
echo "Uploading test files to S3..."
aws s3 cp patient_records.csv "s3://$BUCKET_NAME/test-data/" --region $REGION
aws s3 cp insurance_claims.json "s3://$BUCKET_NAME/test-data/" --region $REGION  
aws s3 cp medical_notes.txt "s3://$BUCKET_NAME/test-data/" --region $REGION

# Clean up
cd - > /dev/null
rm -rf "$TEMP_DIR"

echo "✓ Test ePHI data uploaded to s3://$BUCKET_NAME/test-data/"
echo "Files contain SSNs, phone numbers, and medical information for Macie to detect"
