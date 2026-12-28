# Contributing

Thank you for helping improve the FinTech DevSecOps Platform.

## Scope and safety

- Use synthetic data only. Do not add payment card data, customer information, credentials, tokens, private keys, or real account data.
- Work on a feature branch based on `project-initial-structure`; do not push directly to `main`.
- Never run `terraform apply`, `terraform destroy`, `kubectl apply`, or production deployment workflows without explicit project-owner approval.
- Keep production deployment behind the Jenkins manual approval stage.
- Explain any new AWS resources and their expected ongoing cost.

## Development

Use Python 3.12 and install dependencies:

```bash
make install
make lint
make test
make security
```

For local API development, run `make local-up`. Compose binds its ports to localhost and uses disposable demo credentials. Do not reuse those credentials outside local development.

## Pull requests

Every pull request should include:

- A concise description of the change and its motivation.
- Tests added or updated for behavior changes.
- Security implications and threat-model considerations.
- Terraform plan/validation evidence for infrastructure changes (plan only unless deployment is explicitly approved).
- Screenshots or command output when they materially help reviewers.
- A note about any remaining limitations.

Keep changes focused, use conventional commit messages where practical, and do not claim checks passed unless the checks actually ran successfully.
