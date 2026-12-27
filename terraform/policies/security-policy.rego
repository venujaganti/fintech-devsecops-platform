package fintech.terraform

import rego.v1

deny contains msg if {
  some resource in input.resource_changes
  is_object(resource.change.after)
  resource.type == "aws_s3_bucket"
  resource.change.after.acl == "public-read"
  msg := sprintf("S3 bucket %q must not be publicly readable", [resource.address])
}

deny contains msg if {
  some resource in input.resource_changes
  is_object(resource.change.after)
  resource.type == "aws_security_group_rule"
  resource.change.after.type == "ingress"
  resource.change.after.cidr_blocks[_] == "0.0.0.0/0"
  resource.change.after.from_port == 22
  msg := sprintf("SSH ingress must not be open to the internet: %s", [resource.address])
}

deny contains msg if {
  some resource in input.resource_changes
  is_object(resource.change.after)
  resource.type == "aws_db_instance"
  resource.change.after.publicly_accessible == true
  msg := sprintf("database must not be publicly accessible: %s", [resource.address])
}
