package fintech.iam

import rego.v1

deny contains msg if {
  some action in input.statement.Action
  action == "*"
  msg := "IAM statement must not grant wildcard actions"
}

deny contains msg if {
  some resource in input.statement.Resource
  resource == "*"
  input.statement.Effect == "Allow"
  msg := "IAM allow statement must not grant access to all resources"
}

deny contains msg if {
  input.statement.Effect == "Allow"
  some action in input.statement.Action
  startswith(action, "iam:")
  msg := "workload policies must not grant IAM administration permissions"
}

deny contains msg if {
  input.statement.Principal == "*"
  msg := "trust policies must not trust every principal"
}
