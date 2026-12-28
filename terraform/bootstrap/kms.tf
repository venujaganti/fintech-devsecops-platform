resource "aws_kms_key" "state" {
  description             = "Encryption key for Terraform remote state"
  enable_key_rotation     = true
  deletion_window_in_days = var.kms_deletion_window_days

  policy = data.aws_iam_policy_document.state_key.json

  lifecycle {
    prevent_destroy = false
  }

  tags = {
    Name = "${var.project_name}-terraform-state"
  }
}

resource "aws_kms_alias" "state" {
  name          = "alias/${var.project_name}-terraform-state"
  target_key_id = aws_kms_key.state.key_id
}

data "aws_iam_policy_document" "state_key" {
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
}
