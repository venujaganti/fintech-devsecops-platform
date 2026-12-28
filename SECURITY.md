# Security Policy

## Scope

This repository is a production-inspired learning project. It is not a payment processor and does not establish PCI DSS compliance. Use mock payment data only. Never commit cardholder data, bank credentials, access tokens, private keys, real customer information, or production secrets.

## Reporting a vulnerability

Do not open a public issue containing exploit details, credentials, personal information, or sensitive logs. Contact the repository maintainer privately through the GitHub profile contact method and include:
- affected path or component;
- impact and conditions required to reproduce;
- safe reproduction steps and suggested mitigation.

Allow reasonable time for investigation and remediation before public disclosure.

## Security expectations

- Use least-privilege IAM and short-lived workload identity (OIDC/IRSA).
- Store secrets in AWS Secrets Manager or an approved secret store; never in Git or container images.
- Pin release images by immutable digest and scan before publishing.
- Run containers as non-root, drop Linux capabilities, use read-only root filesystems, and enforce resource limits.
- Keep Kubernetes NetworkPolicies, RBAC, and Pod Security Admission enabled.
- Encrypt data at rest and in transit; restrict database access to application workloads.
- Do not expose the API publicly until authentication and account-level authorization are implemented and reviewed.
- Keep ledger records append-only; correct mistakes with compensating entries.
- Do not include account identifiers, payment identifiers, tokens, or personal data in metrics or alert labels.

## Security checks

Pull requests should run source, dependency, container, Kubernetes, and Terraform security checks. Critical image vulnerabilities block release. Any scanner exception must be narrow, justified, time-bounded, and reviewed.

## Supported versions

The default development branch is the actively maintained project line. Older snapshots may not receive security fixes.
