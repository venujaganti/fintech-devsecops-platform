resource "aws_lb" "this" {
  #checkov:skip=CKV2_AWS_76: The attached regional ACL includes AWSManagedRulesKnownBadInputsRuleSet, which contains Log4JRCE protections; Checkov does not detect this nested managed rule group in this association.
  name                       = substr(var.name, 0, 32)
  internal                   = var.internal
  load_balancer_type         = "application"
  security_groups            = [aws_security_group.alb.id]
  subnets                    = var.public_subnet_ids
  drop_invalid_header_fields = true
  enable_deletion_protection = true
  enable_http2               = true

  access_logs {
    bucket  = aws_s3_bucket.access_logs.bucket
    prefix  = "alb"
    enabled = true
  }

  depends_on = [aws_s3_bucket_policy.access_logs]

  tags = var.tags
}
