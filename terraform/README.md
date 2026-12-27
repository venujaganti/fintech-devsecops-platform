# Terraform infrastructure

Terraform is organized into reusable modules, isolated environments, and a separate state bootstrap.

## Current implementation

- modules/vpc: public, private application, and isolated database subnets; route tables; NACLs; restricted security groups; VPC Flow Logs encrypted with KMS; optional NAT and VPC endpoints.
- modules/kms: customer-managed KMS keys with rotation and configurable role access.
- bootstrap: encrypted/versioned S3 state bucket and KMS key.
- environments/dev: development network and application/storage KMS composition.

Other service modules are implemented in subsequent phases.

## Local workflow (commands only; not executed)

From terraform/bootstrap:

    terraform init
    terraform fmt -check -recursive
    terraform validate
    terraform plan -var='state_bucket_name=REPLACE_WITH_GLOBALLY_UNIQUE_BUCKET'

After review and explicit approval, provision the bootstrap and configure the dev backend:

    cp ../environments/dev/backend.hcl.example ../environments/dev/backend.hcl
    # Edit backend.hcl with the actual bucket name.
    cd ../environments/dev
    terraform init -backend-config=backend.hcl
    terraform fmt -check -recursive
    terraform validate
    terraform plan -var-file=dev.tfvars

Use a local, ignored dev.tfvars created from dev.tfvars.example. Do not commit real tfvars, state files, plans, credentials, or private keys.

## Cost and security defaults

- NAT gateways and interface endpoints are disabled by default because they incur ongoing charges.
- Database subnets have no internet default route.
- Database ingress is limited to the application security group.
- S3 state is encrypted with KMS, versioned, private, and requires TLS.
- KMS keys have automatic rotation and a 30-day deletion window.
- Development and production must use separate state keys and isolated credentials.
- No module is applied automatically by CI.

The database NACL is stateless. Review it with the security groups and actual application/database traffic before deployment. Kubernetes NetworkPolicies are separate and require a CNI that enforces them.
