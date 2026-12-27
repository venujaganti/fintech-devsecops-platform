resource "aws_secretsmanager_secret" "this" {
  #checkov:skip=CKV2_AWS_57: Rotation is deferred until a tested rotation Lambda and app credential-refresh workflow exist; secrets are not populated by Terraform.
  for_each                = var.secret_names
  name                    = "${var.name}/${each.value}"
  description             = "Secret container for ${each.value}; value is managed outside Terraform."
  kms_key_id              = var.kms_key_arn
  recovery_window_in_days = var.recovery_window_in_days

  tags = merge(var.tags, { Name = "${var.name}-${each.value}" })
}
