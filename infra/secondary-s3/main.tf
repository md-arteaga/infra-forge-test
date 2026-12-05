terraform {
  required_version = "= 1.17.2"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "= 6.73.0"
    }
  }
}

variable "aws_account_id" {
  description = "Approved 12-digit AWS lab account supplied by the authorized execution configuration."
  type        = string
  nullable    = false

  validation {
    condition     = can(regex("^[0-9]{12}$", var.aws_account_id))
    error_message = "Provide the approved AWS lab account ID."
  }
}

variable "kms_key_arn" {
  description = "Approved existing customer-managed S3 encryption key in the selected lab account and us-west-2."
  type        = string
  nullable    = false

  validation {
    condition     = can(regex("^arn:aws:kms:us-west-2:${var.aws_account_id}:key/[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$", var.kms_key_arn))
    error_message = "Use an approved existing KMS key ARN from the selected lab account in us-west-2."
  }
}

provider "aws" {
  region              = "us-west-2"
  allowed_account_ids = [var.aws_account_id]

  default_tags {
    tags = {
      Project     = "infraforge-lab"
      Environment = "development"
      ManagedBy   = "Terraform"
      Purpose     = "secondary-s3-review"
    }
  }
}

resource "aws_s3_bucket" "secondary" {
  bucket        = "infraforge-lab-${var.aws_account_id}-secondary-s3"
  force_destroy = false

  lifecycle {
    prevent_destroy = true
  }
}

resource "aws_s3_bucket_public_access_block" "secondary" {
  bucket = aws_s3_bucket.secondary.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_ownership_controls" "secondary" {
  bucket = aws_s3_bucket.secondary.id

  rule {
    object_ownership = "BucketOwnerEnforced"
  }
}

resource "aws_s3_bucket_versioning" "secondary" {
  bucket = aws_s3_bucket.secondary.id

  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "secondary" {
  bucket = aws_s3_bucket.secondary.id

  rule {
    bucket_key_enabled = true

    apply_server_side_encryption_by_default {
      sse_algorithm     = "aws:kms"
      kms_master_key_id = var.kms_key_arn
    }
  }
}

data "aws_iam_policy_document" "secondary" {
  statement {
    sid    = "DenyInsecureTransport"
    effect = "Deny"

    principals {
      type        = "*"
      identifiers = ["*"]
    }

    actions = ["s3:*"]
    resources = [
      aws_s3_bucket.secondary.arn,
      "${aws_s3_bucket.secondary.arn}/*",
    ]

    condition {
      test     = "Bool"
      variable = "aws:SecureTransport"
      values   = ["false"]
    }
  }
}

resource "aws_s3_bucket_policy" "secondary" {
  bucket = aws_s3_bucket.secondary.id
  policy = data.aws_iam_policy_document.secondary.json

  depends_on = [aws_s3_bucket_public_access_block.secondary]
}

output "bucket_name" {
  description = "Name of the secondary private S3 bucket."
  value       = aws_s3_bucket.secondary.id
}

output "bucket_arn" {
  description = "ARN of the secondary private S3 bucket."
  value       = aws_s3_bucket.secondary.arn
}
