package fintech.kubernetes

import rego.v1

containers contains c if {
  some c in input.spec.containers
}

containers contains c if {
  some c in input.spec.initContainers
}

deny contains msg if {
  some c in containers
  c.securityContext.privileged == true
  msg := sprintf("container %q must not run privileged", [c.name])
}

deny contains msg if {
  some c in containers
  c.securityContext.allowPrivilegeEscalation != false
  msg := sprintf("container %q must disable privilege escalation", [c.name])
}

deny contains msg if {
  some c in containers
  not c.securityContext.readOnlyRootFilesystem
  msg := sprintf("container %q must use a read-only root filesystem", [c.name])
}

deny contains msg if {
  some c in containers
  some cap in c.securityContext.capabilities.add
  msg := sprintf("container %q must not add Linux capabilities", [c.name])
}

deny contains msg if {
  input.spec.hostNetwork == true
  msg := "hostNetwork is prohibited for application workloads"
}

deny contains msg if {
  some c in containers
  endswith(c.image, ":latest")
  msg := sprintf("container %q must not use the latest image tag", [c.name])
}
