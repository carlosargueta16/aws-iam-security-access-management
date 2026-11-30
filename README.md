# AWS IAM Security & Access Management

## Project Overview

Implemented a least-privilege access-control environment on AWS using Terraform, IAM roles, and a private S3 bucket.

Simulated a real-world access-denied incident, investigated the underlying IAM permissions, and applied a narrowly scoped security remediation.

**Project:** AWS-004  
**Region:** us-east-2 (Ohio)  
**Environment:** Northstar Solutions (simulated company)

## Technologies Used

- AWS Identity and Access Management (IAM)
- Amazon S3
- AWS Security Token Service (STS)
- AWS CLI
- Terraform
- PowerShell
- GitHub

## Infrastructure

Deployed a private Amazon S3 bucket with:

- Public access blocked
- AES-256 server-side encryption
- Terraform-managed configuration

Created two IAM roles with different permission levels.

## IAM Permissions

| Action | Security Auditor | Storage Engineer |
|---|---|---|
| List bucket contents | Allowed | Allowed |
| Download objects | Allowed | Allowed |
| Upload objects | Denied | Allowed |
| Delete approved test object | Not granted | Allowed after remediation |
| Delete other objects | Not granted | Not granted |

## Project Implementation

1. Authenticated to AWS using the Fresh Canvas profile.
2. Provisioned a private S3 bucket with Terraform.
3. Created IAM policies following least-privilege principles.
4. Created Security Auditor and Storage Engineer IAM roles.
5. Assumed both roles using AWS STS.
6. Verified authorized S3 operations and expected AccessDenied errors.
7. Investigated a Storage Engineer deletion failure.
8. Identified the missing `s3:DeleteObject` permission.
9. Updated the IAM policy using Terraform to permit deletion of only `engineer-upload.txt`.
10. Verified the approved deletion succeeded while deleting `test-document.txt` remained blocked.

## Incident Investigation — INC-4004

**Issue:** Storage Engineer could not delete an approved test object.

**Root Cause:** The IAM policy did not grant `s3:DeleteObject`.

**Resolution:** Added a narrowly scoped permission for the approved object without granting unrestricted delete access.

**Verification:** Successfully deleted the approved object and confirmed other objects remained protected.

## Key Skills Demonstrated

- IAM role assumption and trust policies
- Least-privilege authorization
- S3 access management
- IAM policy troubleshooting
- AWS CLI permission testing
- Terraform security configuration
- Controlled change management
- Incident investigation and remediation

## Conclusion

This project demonstrates how to configure, test, troubleshoot, and remediate AWS access-control permissions while maintaining least-privilege security.
