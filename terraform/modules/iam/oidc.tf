data "aws_iam_policy_document" "workload_assume_role" {
  statement {
    effect  = "Allow"
    actions = ["sts:AssumeRoleWithWebIdentity"]

    principals {
      type        = "Federated"
      identifiers = [var.oidc_provider_arn]
    }

    condition {
      test     = "StringEquals"
      variable = "${replace(var.oidc_issuer_url, "https://", "")}:aud"
      values   = ["sts.amazonaws.com"]
    }

    condition {
      test     = "StringEquals"
      variable = "${replace(var.oidc_issuer_url, "https://", "")}:sub"
      values   = ["system:serviceaccount:${var.namespace}:${var.service_account_name}"]
    }
  }
}

resource "aws_iam_role" "workload" {
  name               = "${var.name}-workload-irsa"
  assume_role_policy = data.aws_iam_policy_document.workload_assume_role.json

  tags = var.tags
}

data "aws_iam_policy_document" "workload_permissions" {
  dynamic "statement" {
    for_each = length(var.secrets_manager_arns) > 0 ? [1] : []
    content {
      sid       = "ReadConfiguredApplicationSecrets"
      effect    = "Allow"
      actions   = ["secretsmanager:GetSecretValue", "secretsmanager:DescribeSecret"]
      resources = var.secrets_manager_arns
    }
  }

  dynamic "statement" {
    for_each = length(var.kms_key_arns) > 0 ? [1] : []
    content {
      sid       = "DecryptConfiguredSecretKeys"
      effect    = "Allow"
      actions   = ["kms:Decrypt", "kms:DescribeKey"]
      resources = var.kms_key_arns
    }
  }
}

resource "aws_iam_role_policy" "workload" {
  count  = length(var.secrets_manager_arns) + length(var.kms_key_arns) > 0 ? 1 : 0
  name   = "${var.name}-workload-secrets"
  role   = aws_iam_role.workload.id
  policy = data.aws_iam_policy_document.workload_permissions.json
}
