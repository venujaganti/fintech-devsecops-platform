data "aws_iam_policy_document" "key" {
  #checkov:skip=CKV_AWS_356: Account-root KMS key policy is the standard IAM delegation mechanism.
  #checkov:skip=CKV_AWS_111: Account-root KMS key policy is the standard IAM delegation mechanism.
  #checkov:skip=CKV_AWS_109: Account-root KMS key policy is the standard IAM delegation mechanism.
  statement {
    sid    = "EnableAccountIAMPolicies"
    effect = "Allow"

    principals {
      type        = "AWS"
      identifiers = ["arn:aws:iam::${data.aws_caller_identity.current.account_id}:root"]
    }

    actions   = ["kms:*"]
    resources = ["*"]
  }

  dynamic "statement" {
    for_each = length(var.key_admin_role_arns) > 0 ? [1] : []
    content {
      sid    = "AllowKeyAdministration"
      effect = "Allow"

      principals {
        type        = "AWS"
        identifiers = var.key_admin_role_arns
      }

      actions = [
        "kms:Create*",
        "kms:Describe*",
        "kms:Enable*",
        "kms:List*",
        "kms:Put*",
        "kms:Update*",
        "kms:Revoke*",
        "kms:Disable*",
        "kms:Get*",
        "kms:Delete*",
        "kms:TagResource",
        "kms:UntagResource",
        "kms:ScheduleKeyDeletion",
        "kms:CancelKeyDeletion"
      ]
      resources = ["*"]
    }
  }

  dynamic "statement" {
    for_each = length(var.key_user_role_arns) > 0 ? [1] : []
    content {
      sid    = "AllowCryptographicUse"
      effect = "Allow"

      principals {
        type        = "AWS"
        identifiers = var.key_user_role_arns
      }

      actions = [
        "kms:Encrypt",
        "kms:Decrypt",
        "kms:ReEncrypt*",
        "kms:GenerateDataKey*",
        "kms:DescribeKey"
      ]
      resources = ["*"]
    }
  }

  dynamic "statement" {
    for_each = length(var.service_principal_arns) > 0 ? [1] : []
    content {
      sid    = "AllowAWSServiceCryptographicUse"
      effect = "Allow"

      principals {
        type        = "Service"
        identifiers = var.service_principal_arns
      }

      actions = [
        "kms:Encrypt",
        "kms:Decrypt",
        "kms:ReEncrypt*",
        "kms:GenerateDataKey*",
        "kms:DescribeKey"
      ]
      resources = ["*"]
    }
  }
  dynamic "statement" {
    for_each = length(var.grant_service_principal_arns) > 0 ? [1] : []
    content {
      sid    = "AllowAWSServiceResourceGrants"
      effect = "Allow"

      principals {
        type        = "Service"
        identifiers = var.grant_service_principal_arns
      }

      actions   = ["kms:CreateGrant", "kms:ListGrants", "kms:RevokeGrant", "kms:DescribeKey"]
      resources = ["*"]

      condition {
        test     = "Bool"
        variable = "kms:GrantIsForAWSResource"
        values   = ["true"]
      }
    }
  }
}
