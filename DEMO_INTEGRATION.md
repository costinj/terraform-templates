# DevOps Course Integration Blueprint

This document defines a practical integration path between:
- `devops-course` (application + infra content)
- `terraform-templates` (portable Terraform/Helm pipeline templates)

Goal: deliver a demo-ready, end-to-end platform flow suitable for a Senior Platform Engineer interview.

## Recommended Operating Model

Use two repositories:
- `devops-course`: workload repo (app code, Dockerfiles, Helm chart, app Terraform)
- `terraform-templates`: template repo (reusable CI/CD patterns)

Rationale:
- Keeps platform templates reusable and clean.
- Keeps app lifecycle independent from template lifecycle.
- Mirrors enterprise platform/workload separation.

## Target Demo Architecture

Use this first:
- CI/CD: GitHub Actions
- Registry: GHCR
- Runtime cluster: kind (local) for fast demo iteration
- Terraform state: backend disabled for tests, then remote backend later
- Environments: `dev`, `tst`, `prd`

Optional swap later:
- AKS via Azure credits
- ACR instead of GHCR

## Repo Contract

## `devops-course` expected layout

```text
devops-course/
  .github/workflows/
    ci-app.yml
    deploy-terraform.yml
    deploy-helm.yml
  fast_app/
  flask_app/
  charts/
    fast-app/
    flask-app/
  infrastructure/
    terraform/
      main.tf
      variables.tf
      outputs.tf
      env/
        dev.tfvars
        tst.tfvars
        prd.tfvars
```

## `terraform-templates` usage model

Consume templates by:
- Copying the relevant workflow/template contract into workload repo, or
- Referencing this repo as a template source in Azure DevOps.

For GitHub Actions, the current portable baseline is:
- `.github/workflows/terraform-portable.yml`

## Pipeline Inputs and Secrets Contract

## GitHub Actions Terraform job

Workflow: `.github/workflows/terraform-portable.yml`

Inputs:
- `terraform_directory`
- `terraform_version`
- `workspace` (`dev|tst|prd`)
- `backend_config_key`
- `backend_disabled`
- `tf_vars`
- `apply`

Secrets:
- `AWS_ROLE_TO_ASSUME` (optional)
- `AWS_REGION` (optional)

Safety:
- `apply` executes only on `refs/heads/main`.

## Workload repo additions (for app delivery)

Required secrets for GHCR:
- `GHCR_USERNAME`
- `GHCR_TOKEN` (or use `GITHUB_TOKEN` with package write permissions)

Required variables:
- `REGISTRY=ghcr.io/<owner>`
- `IMAGE_NAME_FAST=fast-app`
- `IMAGE_NAME_FLASK=flask-app`

## Integration Plan (Execution Order)

1. Standardize environment model.
- Enforce `dev`, `tst`, `prd` across both repos.
- Remove legacy aliases from active template paths before final demo.

2. Create Helm charts in `devops-course`.
- Convert current `infrastructure/k8s/*` manifests to `charts/fast-app` and `charts/flask-app`.
- Parameterize image repository/tag and service type.

3. Add app CI workflow in `devops-course`.
- Build/test both apps.
- Build and push images to GHCR on `main`.

4. Wire Terraform workflow in `devops-course`.
- Reuse the `terraform-portable` pattern.
- Use `backend_disabled=true` during demo dry runs.
- Use `workspace=dev` and `apply=false` for safe checks.

5. Add Helm deploy workflow in `devops-course`.
- Helm lint + template on PR.
- Helm upgrade/install on workflow_dispatch (env-gated).

6. Add smoke tests.
- Validate `/health` endpoints after deploy.
- Optional: validate Flask `/metrics`.

7. Optional production-like upgrade.
- Switch from kind to AKS.
- Introduce remote state backend and OIDC auth.

## Demo Script (Interview-Friendly)

1. Explain platform/workload separation and portability goals.
2. Open PR that changes app code.
3. Show PR checks:
- Terraform PR job (no backend)
- Helm lint/template
- App build/test
4. Merge to `main`.
5. Trigger manual deploy:
- `workspace=dev`
- `backend_disabled=true` for safe run (or real backend if configured)
- `apply=true` on `main` only
6. Verify:
- `kubectl get pods,svc`
- app health endpoints
- optional metrics endpoint

## What To Implement Next

Priority 1:
- Add Helm chart(s) in `devops-course`.
- Add `ci-app.yml` and `deploy-helm.yml` in `devops-course`.

Priority 2:
- Remove remaining org-specific defaults in active templates (`artifactory_server` etc.).
- Simplify active template environment mapping to `dev/tst/prd` only.

Priority 3:
- Add AKS + ACR variant to show cloud portability.
