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
    # key          = "fintech/dev/terraform.tfstate"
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
