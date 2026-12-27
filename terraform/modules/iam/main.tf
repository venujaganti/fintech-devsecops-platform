data "aws_caller_identity" "current" {}

# This module deliberately grants no permissions by default. Add only explicit
# Secrets Manager and KMS ARNs required by the application workload.
