# INC-4004 — S3 Access Denied Investigation

## Incident Summary

**Incident ID:** INC-4004  
**Date:** November 30, 2026  
**Environment:** AWS-004 — Northstar Solutions (Simulated)  
**AWS Region:** us-east-2  
**Affected Role:** northstar-aws004-storage-engineer-role  
**Severity:** Low — Controlled Lab Simulation  
**Status:** Resolved

## 1. Incident Description

A Storage Engineer was unable to delete an approved test object from a private Amazon S3 bucket.

The operation returned an `AccessDenied` error, indicating that the assumed IAM role lacked permission to perform the requested action.

The objective was to investigate the authorization failure, identify the cause, implement a narrowly scoped permission change, and verify that other objects remained protected.

## 2. Initial Investigation

The Storage Engineer successfully assumed the IAM role and performed authorized S3 operations, including uploading and downloading objects.

However, the following command failed:

`aws s3 rm "s3://$bucket/engineer-upload.txt" --profile aws004-engineer --region us-east-2`

AWS reported that no identity-based policy allowed the `s3:DeleteObject` action.

Reviewed the role's IAM policy and confirmed it granted:

- `s3:ListBucket`
- `s3:GetObject`
- `s3:PutObject`

The policy did not grant `s3:DeleteObject`.

## 3. Root Cause

The Storage Engineer's original IAM policy intentionally excluded deletion permissions as part of its least-privilege design.

The requested deletion therefore failed because no applicable identity-based policy granted `s3:DeleteObject` for the object.

## 4. Remediation

For the controlled lab, an exception was approved to delete one specific test object: `engineer-upload.txt`.

Updated the Terraform-managed IAM policy by adding a separate statement allowing:

**Action:** `s3:DeleteObject`

**Resource:** The ARN of the AWS-004 bucket followed by `/engineer-upload.txt`

The change was validated with `terraform validate`, reviewed with `terraform plan`, and deployed using `terraform apply`.

**Terraform result:** 0 resources added, 1 changed, 0 destroyed.

## 5. Verification

After applying the updated IAM policy, repeated the original deletion command.

**Test A — Approved object**

`engineer-upload.txt`

**Result:** Deletion succeeded.

**Test B — Protected object**

`test-document.txt`

**Result:** Deletion failed with `AccessDenied`.

This confirmed that the newly granted permission was restricted to the authorized object.

## 6. Lessons Learned

- IAM permissions must be evaluated against the requested action and specific resource ARN.
- An absent `Allow` statement can result in an implicit denial.
- IAM role permissions can be verified by assuming the role and performing controlled AWS CLI operations.
- Terraform provides a reviewable method for applying access-control changes.
- Least privilege can be preserved by granting permissions only to the required resource.
- A request for access does not automatically justify granting broader permissions.

## 7. Final Outcome

The access-denied incident was resolved for the approved test object.

The Storage Engineer retained its original read and upload permissions, gained deletion permission for only the approved object, and remained unable to delete other protected objects.

**Final status:** Resolved — Least-privilege controls verified.
