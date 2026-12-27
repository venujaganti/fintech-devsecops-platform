# Terraform infrastructure

Terraform is organized into reusable modules, isolated environments, and a separate state bootstrap.

## Current implementation

- modules/vpc: public, private application, and isolated database subnets; route tables; NACLs; restricted security groups; KMS-encrypted VPC Flow Logs; optional NAT and VPC endpoints.
- modules/kms: customer-managed KMS keys with automatic rotation and configurable role access.
- modules/eks: private-first EKS control plane, managed private node group, control-plane audit logs, EKS access entries, and managed add-ons.
- modules/iam: OIDC-trusted workload role (IRSA), restricted to one Kubernetes namespace and service account; optional explicit Secrets Manager and KMS permissions.
- modules/ecr: immutable image tags, scan-on-push, encryption, repository transport policy, and image lifecycle retention.
- bootstrap: encrypted/versioned S3 state bucket, access logging, and KMS key.
- environments/dev: composition of network, KMS, EKS, workload IAM, and ECR modules.

## EKS connectivity and access

The Kubernetes API endpoint is private by default. Administration requires a network path into the VPC (for example, a secured management host or VPN). If public access is explicitly enabled, provide a narrow trusted CIDR allowlist; do not use 0.0.0.0/0.

Managed nodes are placed in private subnets. They need outbound access to AWS services for bootstrap, image pulls, and runtime integrations. Before provisioning, enable either a NAT gateway or the required VPC endpoints (including ECR API, ECR Docker, S3 gateway, and STS). Both options can incur ongoing charges. The current development defaults disable NAT and endpoints to avoid silently creating billable networking resources; the EKS node group will not become healthy until suitable egress is configured.

The EKS module creates a dedicated OIDC provider. The VPC CNI uses a separate IRSA role instead of attaching its broad policy to the worker-node role. The application IRSA role has no permissions by default; pass only the exact secret and KMS ARNs it needs. ECR repositories use immutable tags and scan images on push.

## Local workflow (commands only; not executed)

From terraform/bootstrap:

    terraform init
    terraform fmt -check -recursive
    terraform validate
    terraform plan -var='state_bucket_name=REPLACE_WITH_GLOBALLY_UNIQUE_BUCKET'

After review and explicit approval, provision the bootstrap and configure the dev backend:

    cd ../environments/dev
    # Create a local, ignored backend.hcl containing:
    # bucket       = "your-unique-state-bucket"
    # key          = "fintech-devsecops/dev/terraform.tfstate"
    # region       = "ap-south-1"
    # encrypt      = true
    # use_lockfile = true
    terraform init -backend-config=backend.hcl
    terraform fmt -check -recursive
    terraform validate
    terraform plan -var-file=dev.tfvars

Use a local, ignored dev.tfvars created from dev.tfvars.example. Do not commit real tfvars, state files, plans, credentials, or private keys.

## Cost and security defaults

- NAT gateways and interface endpoints are disabled by default because they incur ongoing charges.
- EKS control plane, managed EC2 nodes, ECR storage, CloudWatch logs, KMS keys, and data transfer can also incur charges.
- Database subnets have no internet default route.
- Database ingress is limited to the application security group.
- S3 state is encrypted with KMS, versioned, private, access-logged, and requires TLS.
- KMS keys have automatic rotation and a 30-day deletion window.
- Development and production must use separate state keys and isolated credentials.
- No module is applied automatically by CI.

The database NACL is stateless. Review it with the security groups and actual application/database traffic before deployment. Kubernetes NetworkPolicies are separate and require a CNI that enforces them. This portfolio implementation is not a claim of PCI DSS certification or formal compliance.

## Database, secrets, ingress, and monitoring modules

- modules/rds: private PostgreSQL RDS in isolated database subnets, KMS encryption, generated master credentials managed by RDS/Secrets Manager, automated backups, deletion protection, final snapshots, PostgreSQL TLS enforcement, and optional Multi-AZ.
- modules/secrets_manager: creates encrypted secret containers only. Terraform intentionally does not manage secret values. Populate application JWT and least-privilege database-user secrets through a secure out-of-band process.
- modules/acm and modules/route53: DNS-validated ACM certificate and Route 53 alias record for a domain/hosted zone you own.
- modules/alb: HTTPS listener with HTTP-to-HTTPS redirect, modern TLS policy, invalid-header rejection, deletion protection, and an IP target group.
- modules/cloudwatch: encrypted application and RDS log groups, RDS/ALB alarms, and an operations dashboard.

RDS and public ingress are disabled by default in the dev environment to avoid unexpected database, load balancer, certificate, and DNS costs. Set enable_rds only after reviewing the estimate. Set enable_public_ingress only after supplying api_domain_name and route53_hosted_zone_id. The domain must be registered/hosted in the specified Route 53 zone for ACM DNS validation to complete.

The RDS master credential is generated and managed by RDS. It is for controlled administration only and is not granted to the application IRSA role. Create a separate least-privilege PostgreSQL application user, store its credential in the application secret container, and grant only that secret ARN to the workload role. Terraform creates the secret containers but never writes their values to state.

The standalone ALB target group is an infrastructure foundation; it does not discover/register Kubernetes pods by itself. Before enabling public ingress, integrate the AWS Load Balancer Controller or another explicit target-registration mechanism, configure the Kubernetes Service/Ingress, and verify the target group health checks. Do not expose the API until that integration and security review are complete.

EKS worker nodes use the EKS-managed cluster security group. The dev composition adds narrowly scoped ingress from that group to the RDS security group on PostgreSQL, and from the ALB security group to the configured application target port when public ingress is enabled. Kubernetes NetworkPolicies and pod-level security remain additional controls.

The portfolio stack is not certified as PCI DSS compliant. Use only synthetic payment data and never use real cardholder data or production banking credentials.

The EKS cluster uses the storage KMS key for Kubernetes Secret envelope encryption and control-plane log-group encryption. The key policy grants the EKS service principal cryptographic use and permits only AWS-resource-scoped grants. Review KMS key policy changes carefully; key policies are a security boundary.

The optional public ALB is protected by an AWS WAFv2 regional ACL with AWS Common Rule Set, Known Bad Inputs (including Log4JRCE), SQL injection managed rules, and per-IP rate limiting. WAF logs are retained for one year in a KMS-encrypted CloudWatch log group; Authorization and Cookie headers are redacted. ALB access logs are retained in a private, versioned S3 bucket using SSE-S3 because ELB log delivery does not support SSE-KMS for this destination.

RDS enables IAM database authentication, Performance Insights encrypted with the project KMS key, and 60-second Enhanced Monitoring. The dev environment keeps Multi-AZ disabled to control cost; production must enable Multi-AZ and validate recovery objectives. CloudWatch log retention defaults to 365 days.


## Production environment

The isolated production root is `environments/prod`. It has its own backend configuration and `prod.tfvars.example`. Configure a distinct S3 state key such as `fintech-devsecops/prod/terraform.tfstate`; never reuse the development state key. The production example enables redundant NAT gateways, VPC endpoints, Multi-AZ RDS, longer backup retention, and at least two EKS nodes. These choices incur material ongoing AWS charges.

Public ingress remains disabled by default because the AWS Load Balancer Controller and target registration path must be integrated and tested first. Update the production NetworkPolicy CIDRs whenever the production VPC/subnet CIDRs change.


## Audit status and remaining infrastructure work

The development and production environment roots now share the same module composition but use separate state keys and network CIDRs. The generic `modules/ec2` and `modules/s3` directories are still placeholders; S3 state bootstrap and ALB access-log bucket resources are implemented separately. A reusable EC2 management-host module and generic application S3 module remain future work.

Terraform formatting and provider compatibility are configured for the environment roots and implemented modules. Full validation of the expanded production root and all module directories is still pending in GitHub Actions. Do not treat the Terraform layer as deployment-ready until that validation and a reviewed plan succeed.
