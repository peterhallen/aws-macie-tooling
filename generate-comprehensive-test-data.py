#!/usr/bin/env python3

import json
import csv
import random
import boto3
import argparse
from datetime import datetime, timedelta
import tempfile
import os

def generate_fake_ssn():
    """Generate fake SSN for testing"""
    return f"{random.randint(100,999)}-{random.randint(10,99)}-{random.randint(1000,9999)}"

def generate_fake_phone():
    """Generate fake phone number"""
    return f"({random.randint(100,999)}) {random.randint(100,999)}-{random.randint(1000,9999)}"

def generate_fake_email(first, last):
    """Generate fake email"""
    domains = ["email.com", "test.org", "example.net", "demo.com"]
    return f"{first.lower()}.{last.lower()}@{random.choice(domains)}"

def generate_patient_data(num_records=50):
    """Generate patient records with ePHI"""
    first_names = ["John", "Jane", "Michael", "Sarah", "David", "Lisa", "Robert", "Emily", "James", "Ashley"]
    last_names = ["Smith", "Johnson", "Williams", "Brown", "Jones", "Garcia", "Miller", "Davis", "Rodriguez", "Martinez"]
    
    patients = []
    for i in range(num_records):
        first = random.choice(first_names)
        last = random.choice(last_names)
        dob = datetime.now() - timedelta(days=random.randint(18*365, 80*365))
        
        patient = {
            "PatientID": f"P{i+1:03d}",
            "FirstName": first,
            "LastName": last,
            "DOB": dob.strftime("%Y-%m-%d"),
            "SSN": generate_fake_ssn(),
            "Phone": generate_fake_phone(),
            "Email": generate_fake_email(first, last),
            "Address": f"{random.randint(100,9999)} {random.choice(['Main', 'Oak', 'Pine', 'Elm'])} {random.choice(['St', 'Ave', 'Rd'])}, City, ST {random.randint(10000,99999)}",
            "MedicalRecordNumber": f"MRN-{random.randint(100000,999999)}",
            "CreditCard": f"{random.randint(4000,4999)}-{random.randint(1000,9999)}-{random.randint(1000,9999)}-{random.randint(1000,9999)}"
        }
        patients.append(patient)
    
    return patients

def upload_to_s3(bucket_name, region):
    """Generate and upload test data to S3"""
    s3 = boto3.client('s3', region_name=region)
    
    with tempfile.TemporaryDirectory() as temp_dir:
        # Generate patient CSV
        patients = generate_patient_data(50)
        csv_file = os.path.join(temp_dir, 'patients.csv')
        
        with open(csv_file, 'w', newline='') as f:
            writer = csv.DictWriter(f, fieldnames=patients[0].keys())
            writer.writeheader()
            writer.writerows(patients)
        
        # Generate medical records JSON
        json_file = os.path.join(temp_dir, 'medical_records.json')
        with open(json_file, 'w') as f:
            json.dump(patients[:10], f, indent=2)
        
        # Generate unstructured text with ePHI
        text_file = os.path.join(temp_dir, 'clinical_notes.txt')
        with open(text_file, 'w') as f:
            for patient in patients[:5]:
                f.write(f"Patient: {patient['FirstName']} {patient['LastName']}\n")
                f.write(f"SSN: {patient['SSN']}\n")
                f.write(f"Phone: {patient['Phone']}\n")
                f.write(f"Credit Card: {patient['CreditCard']}\n")
                f.write(f"Medical Record: {patient['MedicalRecordNumber']}\n")
                f.write("Clinical Notes: Patient presents with routine symptoms.\n")
                f.write("-" * 50 + "\n\n")
        
        # Upload files
        files = [
            ('patients.csv', csv_file),
            ('medical_records.json', json_file), 
            ('clinical_notes.txt', text_file)
        ]
        
        for s3_key, local_file in files:
            s3.upload_file(local_file, bucket_name, f'test-ephi-data/{s3_key}')
            print(f"✓ Uploaded {s3_key}")

if __name__ == "__main__":
    parser = argparse.ArgumentParser(description='Generate comprehensive ePHI test data')
    parser.add_argument('bucket', help='S3 bucket name')
    parser.add_argument('--region', default='us-east-1', help='AWS region')
    
    args = parser.parse_args()
    
    print(f"Generating comprehensive ePHI test data for bucket: {args.bucket}")
    upload_to_s3(args.bucket, args.region)
    print("✓ All test data uploaded successfully")
    print("Data includes: SSNs, phone numbers, emails, credit cards, and medical records")
