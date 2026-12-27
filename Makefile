SHELL := /usr/bin/env bash
.DEFAULT_GOAL := help
PYTHON ?= python3
VENV := application/.venv/bin
COMPOSE := docker compose

.PHONY: help install lint test security local-up local-down local-logs docker-build kustomize-build fmt terraform-fmt terraform-validate terraform-scan policy-check

help:
	@printf '%s\n' 'install lint test security local-up local-down local-logs docker-build kustomize-build fmt terraform-fmt terraform-validate terraform-scan policy-check'

install:
	$(PYTHON) -m venv application/.venv
	$(VENV)/python -m pip install --upgrade pip
	$(VENV)/pip install -r application/requirements-dev.txt

lint:
	$(VENV)/ruff check application/app application/tests

test:
	$(VENV)/pytest --cov=application/app --cov-report=term-missing application/tests

security:
	$(VENV)/bandit -r application/app -ll
	$(VENV)/pip-audit -r application/requirements.txt

local-up:
	$(COMPOSE) up --build -d

local-down:
	$(COMPOSE) down

local-logs:
	$(COMPOSE) logs -f --tail=100

docker-build:
	docker build --pull -t fintech-payment-api:local application

kustomize-build:
	kubectl kustomize kubernetes/base >/dev/null
	kubectl kustomize kubernetes/overlays/dev >/dev/null
	kubectl kustomize kubernetes/overlays/prod >/dev/null

fmt:
	$(VENV)/ruff format application/app application/tests

terraform-fmt:
	terraform fmt -check -recursive terraform

terraform-validate:
	@find terraform -type f -name '*.tf' -exec dirname {} \\; | sort -u | while read -r dir; do \
		terraform -chdir="$$dir" init -backend=false -input=false; \
		terraform -chdir="$$dir" validate; \
	done

terraform-scan:
	checkov --directory terraform --quiet --compact

policy-check:
	bash scripts/security/evaluate_policies.sh
