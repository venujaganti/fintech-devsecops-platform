# FinTech DevSecOps Platform

A production-inspired learning platform demonstrating secure API engineering, AWS infrastructure as code, Kubernetes hardening, CI/CD security gates, and observability. It uses synthetic accounts and mock payment transfers only. It is not a real payment processor and does not claim PCI DSS certification.

## Architecture

- **API:** Python 3.12, FastAPI, SQLAlchemy, PostgreSQL, Alembic, Prometheus metrics.
- **Infrastructure:** Terraform modules for VPC, KMS, IAM, ECR, EKS, RDS, ALB, Route 53, ACM, CloudWatch, and Secrets Manager, plus encrypted S3 state and ALB logging foundations.
- **Container and orchestration:** Docker, Kubernetes, Kustomize, EKS, NetworkPolicies, RBAC, Pod Security, HPA, and PDB.
- **CI/CD:** GitHub pull-request checks and Jenkins pipeline with lint, tests, Bandit, pip-audit, Docker, Trivy, Terraform validation, and Checkov.
- **Policy as code:** OPA/Rego policies for image, IAM, Kubernetes, and Terraform controls.
- **Observability:** Prometheus, Grafana dashboards, alert rules, and CloudWatch foundations.

## Repository layout

```text
application/       FastAPI service, migrations, and tests
terraform/         Bootstrap, isolated dev/prod environments, reusable AWS modules
kubernetes/        Hardened base manifests and dev/prod overlays
jenkins/           Jenkins pipeline and reusable CI scripts
monitoring/        Prometheus rules, Grafana dashboards, Helm values
security/          Scanner configuration and OPA/Rego policies
scripts/           Setup, development, security, deployment, cleanup helpers
.github/           Pull request and security workflows
```

## Quick start (local development)

Requirements: Git, Python 3.12+, Docker Engine/Desktop with the Compose plugin, and Make (or run the commands directly).

1. Clone the repository and switch to the implementation branch:

   ```bash
   git clone https://github.com/venujaganti/fintech-devsecops-platform.git
   cd fintech-devsecops-platform
   git switch project-initial-structure
   ```

2. Install the Python development dependencies:

   ```bash
   make install
   ```

3. Start the local PostgreSQL database and API:

   ```bash
   make local-up
   ```

4. Apply the database migrations from the API container:

   ```bash
   docker compose exec api alembic upgrade head
   ```

5. Open the local endpoints:

   - API: http://127.0.0.1:8000
   - Interactive API docs: http://127.0.0.1:8000/docs
   - Liveness: http://127.0.0.1:8000/api/v1/api/v1/health/live
   - Readiness: http://127.0.0.1:8000/api/v1/api/v1/health/ready
   - Prometheus metrics: http://127.0.0.1:8000/metrics

The Compose database password is a hard-coded **local-only demo credential**. Never reuse it outside local development. Compose binds published ports to loopback. Do not expose this stack to a public network.

Stop local containers with `make local-down`. The named PostgreSQL volume remains so local data persists; remove it only when you intentionally want to delete local demo data (`docker compose down --volumes`).

## Developer commands

| Command | Purpose |
|---|---|
| `make install` | Create the app virtual environment and install dev dependencies |
| `make lint` | Run Ruff |
| `make test` | Run pytest with coverage |
| `make security` | Run Bandit and pip-audit |
| `make local-up` | Build and start local API + PostgreSQL |
| `make local-down` | Stop local containers |
| `make local-logs` | Follow container logs |
| `make fmt` | Format Python code |
| `make terraform-fmt` | Check Terraform formatting |
| `make terraform-validate` | Initialize without a backend and validate Terraform directories |
| `make terraform-scan` | Scan Terraform with Checkov |
| `make policy-check` | Evaluate Rego policy tests and manifests (Conftest required) |

Run setup checks with `bash scripts/setup/check_prerequisites.sh`. Run `bash scripts/setup/install_tools.sh` to install the Python project dependencies. Terraform, kubectl, Helm, Trivy, Checkov, and Conftest should be installed using their official vendor instructions for your operating system.

Install Git hooks with:

```bash
application/.venv/bin/pre-commit install
application/.venv/bin/pre-commit run --all-files
```

## CI/CD workflow

Pull requests should pass GitHub checks before review. Jenkins executes the broader pipeline:

1. Checkout and toolchain checks.
2. Python dependency installation, lint, unit/integration tests.
3. Bandit and pip-audit.
4. Terraform fmt, validate, and Checkov.
5. Docker build and Trivy image scan.
6. Optional ECR push and development deployment.
7. Production deployment only after an explicit manual approval.

The Jenkins pipeline defaults all push/deployment parameters to false. Configure Jenkins with `ECR_REPOSITORY_URL`, `DEV_EKS_CLUSTER_NAME`, and `PROD_EKS_CLUSTER_NAME`, plus the required AWS region and a short-lived AWS role (prefer OIDC/federation). The production stage also requires the Jenkins manual approval input. Do not store AWS access keys in the repository or pipeline source.

## Security model and known limitations

- Use synthetic data only. Never use real card numbers, bank credentials, personal customer data, or production secrets.
- API authentication/authorization and account ownership enforcement still require completion and security review before public exposure. The JWT helper currently present in the application must not be treated as complete route protection.
- Ledger immutability should be enforced at the database boundary before production use; corrections should use compensating entries.
- Idempotency and transfer behavior need PostgreSQL concurrency/integration testing; SQLite tests do not prove row-lock behavior.
- NetworkPolicies require a Kubernetes CNI that enforces them. RDS is outside the cluster; restrict pod egress to the database network and port.
- External Secrets Operator, ClusterSecretStore, AWS Load Balancer Controller, EKS add-ons, and workload IAM bindings must be installed/configured before dependent manifests work.
- Monitoring Helm values and Prometheus CRDs must be installed before applying ServiceMonitor and PrometheusRule objects.
- Terraform modules and Kubernetes manifests are implementation foundations; validation and deployment must be performed in a controlled environment.

## AWS cost and deployment safety

EKS control plane, EC2 nodes, NAT gateways, VPC interface endpoints, RDS, ALB/WAF, KMS keys, CloudWatch logs, storage, and data transfer may incur charges. NAT and optional public ingress/RDS settings are not enabled by default in the dev composition; review the Terraform plan and cost estimate before enabling them.

No Terraform apply, Kubernetes apply, AWS provisioning, or production deployment is performed by repository setup. Do not run `terraform apply`, `kubectl apply`, or cleanup/destruction commands without explicit authorization and a reviewed plan. The cleanup helper intentionally does not destroy resources.

## Project status

The repository is being built phase by phase on `project-initial-structure`. Code being committed does not mean it has passed runtime, security, Terraform, Kubernetes, or AWS validation. Record verified test and deployment evidence as those activities are deliberately performed.


## Environment separation

Terraform has independent roots under `terraform/environments/dev` and `terraform/environments/prod`. Each uses its own S3 backend key. Copy the relevant `*.tfvars.example` to an ignored `*.tfvars` file and configure a backend file locally. The production example enables Multi-AZ RDS, redundant NAT, service endpoints, and a multi-node EKS baseline; these defaults are substantially more expensive. Production public ingress remains disabled until the ALB controller, DNS, certificate, and target registration integration is reviewed.

The production Kustomize overlay also replaces the development network CIDRs with its production subnet CIDRs. If you change Terraform CIDRs, update the matching NetworkPolicy overlays before deploying.


The Kubernetes Ingress manifest is intentionally excluded from the default Kustomize resource set. It is an internal-only template; do not apply it until AWS Load Balancer Controller, target registration, TLS, security groups, NetworkPolicies, and observability have been configured and reviewed. This prevents a routine base deployment from unexpectedly creating a billable load balancer.
