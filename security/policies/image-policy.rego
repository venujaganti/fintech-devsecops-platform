package fintech.image

import rego.v1

deny contains msg if {
  input.image.tag == "latest"
  msg := "image must use an immutable, explicit tag; latest is prohibited"
}

deny contains msg if {
  not input.image.digest
  msg := "image must be pinned by digest for release deployment"
}

deny contains msg if {
  input.image.registry != input.allowed_registry
  msg := "image must be pulled from the approved private registry"
}

deny contains msg if {
  input.image.critical_vulnerabilities > 0
  msg := "image contains unresolved critical vulnerabilities"
}

deny contains msg if {
  input.image.signature_verified != true
  msg := "release image signature verification is required"
}
