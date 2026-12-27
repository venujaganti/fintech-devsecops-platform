# Jenkins CI

The pipeline runs Python linting, tests, Bandit, pip-audit, Docker build, and a Trivy scan that fails on CRITICAL vulnerabilities.

## Agent prerequisites

- Git
- Python 3.12
- Docker CLI and access to a Docker daemon
- Trivy
- A Linux shell compatible with the pipeline

The Jenkins agent must have permission to run Docker commands. Do not solve Docker permission issues by running the Jenkins agent as root.

## Safety defaults

- The pipeline builds an image locally on the agent.
- It does not push images to ECR.
- It does not run Terraform apply.
- It does not deploy to EKS.
- Production deployment remains a separate manually approved release process.

Install the plugin IDs listed in plugins.txt before creating the pipeline job. Configure the job to load jenkins/Jenkinsfile from the repository.
