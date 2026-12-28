# Terraform state bootstrap

This stack creates the encrypted, versioned S3 bucket used by environment state.

## Safe bootstrap sequence

1. Configure AWS credentials using an approved AWS CLI profile or federated identity.
2. Set a globally unique bucket name in a local terraform.tfvars file (never commit account-specific values).
3. Run terraform init, terraform fmt -check, terraform validate, and inspect terraform plan.
4. Only after explicit approval, apply this bootstrap stack.
5. Copy terraform/environments/dev/backend.hcl.example to backend.hcl, replace the bucket placeholder, and initialize the environment backend with terraform init -backend-config=backend.hcl.

The bootstrap stack starts with local state. Secure that initial state file and migrate it to the remote bucket only after the bucket exists and its policy is verified.

## Locking

The environment backend uses native S3 lockfiles (use_lockfile = true). DynamoDB locking is not provisioned for new backend configurations.

## Important

The state bucket and KMS key have prevent_destroy enabled. Keep state versions; do not disable versioning or remove the bucket protection as a shortcut. The bootstrap itself is not executed by CI.
