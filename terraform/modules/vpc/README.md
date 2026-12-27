# VPC module

Creates public, private application, and isolated database subnets across at least two AZs.

- Public subnets host internet-facing load balancers only.
- Private subnets host application and EKS workloads.
- Database subnets have no default internet route.
- Database security group ingress is limited to the application security group.
- NAT is disabled by default; enable it explicitly when private workloads require outbound internet.
- S3 gateway and selected interface endpoints are optional.

The private NACL is intentionally permissive within the VPC because security groups and Kubernetes network policies provide workload-level controls. The database NACL permits PostgreSQL (or the configured DB port) from the VPC and ephemeral return traffic; security groups remain the primary stateful boundary. Review NACL rules against actual client CIDRs and ports before production use.

A single NAT gateway is a cost-saving development option and a single point of failure. Use one NAT gateway per AZ for production resilience.
