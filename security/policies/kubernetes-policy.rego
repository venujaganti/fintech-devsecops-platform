package fintech.kubernetes

import rego.v1

# Accept a Pod directly or the pod template from common workload controllers.
pod_spec := input.spec if {
  input.kind == "Pod"
}

pod_spec := input.spec.template.spec if {
  input.kind in {"Deployment", "StatefulSet", "DaemonSet", "ReplicaSet", "Job"}
}

pod_spec := input.spec.jobTemplate.spec.template.spec if {
  input.kind == "CronJob"
}

containers contains c if {
  some c in object.get(pod_spec, "containers", [])
}

containers contains c if {
  some c in object.get(pod_spec, "initContainers", [])
}

deny contains msg if {
  some c in containers
  sc := object.get(c, "securityContext", {})
  object.get(sc, "privileged", false) == true
  msg := sprintf("container %q must not run privileged", [c.name])
}

deny contains msg if {
  some c in containers
  sc := object.get(c, "securityContext", {})
  object.get(sc, "allowPrivilegeEscalation", true) != false
  msg := sprintf("container %q must disable privilege escalation", [c.name])
}

deny contains msg if {
  some c in containers
  sc := object.get(c, "securityContext", {})
  object.get(sc, "readOnlyRootFilesystem", false) != true
  msg := sprintf("container %q must use a read-only root filesystem", [c.name])
}

deny contains msg if {
  some c in containers
  sc := object.get(c, "securityContext", {})
  capabilities := object.get(sc, "capabilities", {})
  some cap in object.get(capabilities, "add", [])
  msg := sprintf("container %q must not add Linux capabilities", [c.name])
}

deny contains msg if {
  object.get(pod_spec, "hostNetwork", false) == true
  msg := "hostNetwork is prohibited for application workloads"
}

deny contains msg if {
  some c in containers
  endswith(object.get(c, "image", ""), ":latest")
  msg := sprintf("container %q must not use the latest image tag", [c.name])
}
