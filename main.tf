
terraform {
  required_version = ">= 1.5.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

# Connect to our AWS environment
provider "aws" {
  region  = "us-east-2"
  profile = "fresh-canvas"
}

# Identify our AWS account
data "aws_caller_identity" "current" {}

# Create a private S3 bucket
resource "aws_s3_bucket" "northstar" {
  bucket_prefix = "northstar-aws004-${data.aws_caller_identity.current.account_id}-"

  tags = {
    Name    = "northstar-iam-security"
    Project = "AWS-004"
    Owner   = "Northstar Solutions"
  }
}

# Block all public access
resource "aws_s3_bucket_public_access_block" "northstar" {
  bucket = aws_s3_bucket.northstar.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

# Configure default encryption
resource "aws_s3_bucket_server_side_encryption_configuration" "northstar" {
  bucket = aws_s3_bucket.northstar.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

# Display the generated bucket name
output "s3_bucket_name" {
  description = "Private S3 bucket for AWS-004"
  value       = aws_s3_bucket.northstar.id
}


# AWS-004: Security Auditor IAM Policy
resource "aws_iam_policy" "auditor" {
  name        = "northstar-aws004-auditor-policy"
  description = "Read-only access to the AWS-004 S3 bucket"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "ListProjectBucket"
        Effect = "Allow"
        Action = [
          "s3:ListBucket"
        ]
        Resource = aws_s3_bucket.northstar.arn
      },
      {
        Sid    = "ReadProjectObjects"
        Effect = "Allow"
        Action = [
          "s3:GetObject"
        ]
        Resource = "${aws_s3_bucket.northstar.arn}/*"
      }
    ]
  })

  tags = {
    Project = "AWS-004"
  }
}


# AWS-004: Storage Engineer IAM Policy
resource "aws_iam_policy" "storage_engineer" {
  name        = "northstar-aws004-storage-engineer-policy"
  description = "List, upload, and download objects in the AWS-004 S3 bucket"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "ListProjectBucket"
        Effect = "Allow"
        Action = [
          "s3:ListBucket"
        ]
        Resource = aws_s3_bucket.northstar.arn
      },
      {
        Sid    = "ReadWriteProjectObjects"
        Effect = "Allow"
        Action = [
          "s3:GetObject",
          "s3:PutObject"
        ]
        
      Resource = "${aws_s3_bucket.northstar.arn}/*"
    },
    {
      Sid    = "DeleteApprovedTestFile"
      Effect = "Allow"
      Action = [
        "s3:DeleteObject"
      ]
      Resource = "${aws_s3_bucket.northstar.arn}/engineer-upload.txt"
    }
  ]
})


  tags = {
    Project = "AWS-004"
  }
}


# AWS-004: Trust policy for lab roles
# Delegates role assumption to authorized identities
# within our own AWS account.

data "aws_iam_policy_document" "lab_trust" {
  statement {
    effect = "Allow"

    actions = [
      "sts:AssumeRole"
    ]

    principals {
      type = "AWS"

      identifiers = [
        "arn:aws:iam::${data.aws_caller_identity.current.account_id}:root"
      ]
    }
  }
}

# Security Auditor role
resource "aws_iam_role" "auditor" {
  name               = "northstar-aws004-auditor-role"
  assume_role_policy = data.aws_iam_policy_document.lab_trust.json

  tags = {
    Project = "AWS-004"
  }
}

# Storage Engineer role
resource "aws_iam_role" "storage_engineer" {
  name               = "northstar-aws004-storage-engineer-role"
  assume_role_policy = data.aws_iam_policy_document.lab_trust.json

  tags = {
    Project = "AWS-004"
  }
}

# Attach the read-only policy to the Auditor role
resource "aws_iam_role_policy_attachment" "auditor" {
  role       = aws_iam_role.auditor.name
  policy_arn = aws_iam_policy.auditor.arn
}

# Attach the upload/download policy to the Storage Engineer role
resource "aws_iam_role_policy_attachment" "storage_engineer" {
  role       = aws_iam_role.storage_engineer.name
  policy_arn = aws_iam_policy.storage_engineer.arn
}
