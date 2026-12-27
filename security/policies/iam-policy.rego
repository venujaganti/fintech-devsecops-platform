package fintech.iam

import rego.v1

# IAM policies commonly encode Action and Resource as either a string or array.
statements contains s if {
  some s in object.get(input, "Statement", [])
}

statements contains s if {
  is_object(object.get(input, "Statement", null))
  s := input.Statement
}

actions(s) := [s.Action] if {
  is_string(s.Action)
}

actions(s) := s.Action if {
  is_array(s.Action)
}

resources(s) := [s.Resource] if {
  is_string(s.Resource)
}

resources(s) := s.Resource if {
  is_array(s.Resource)
}

deny contains msg if {
  some s in statements
  some action in actions(s)
  action == "*" or endswith(action, ":*")
  msg := "IAM statement must not grant wildcard actions"
}

deny contains msg if {
  some s in statements
  object.get(s, "Effect", "") == "Allow"
  some resource in resources(s)
  resource == "*"
  msg := "IAM allow statement must not grant access to all resources"
}

deny contains msg if {
  some s in statements
  object.get(s, "Effect", "") == "Allow"
  some action in actions(s)
  startswith(action, "iam:")
  msg := "workload policies must not grant IAM administration permissions"
}

deny contains msg if {
  some s in statements
  principal := object.get(s, "Principal", null)
  principal == "*"
  msg := "trust policies must not trust every principal"
}

deny contains msg if {
  some s in statements
  principal := object.get(s, "Principal", {})
  is_object(principal)
  some value in object.values(principal)
  value == "*"
  msg := "trust policies must not trust every principal"
}
