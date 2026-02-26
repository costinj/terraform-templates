# Terraform Templates (Portable)

This repo is a portability-focused subset for:
- Terraform generic pipeline flow
- Helm generic pipeline flow
- GitHub Actions Terraform execution (`.github/workflows/terraform-portable.yml`)

## No Private Extensions

Templates were rewritten to avoid private/custom Azure DevOps extensions.
They now rely on built-in tasks and shell-based steps.

## Required Tooling (Agent/Runner)

For Azure DevOps self-hosted agents and local validation:
- `bash`
- `curl`
- `jq`
- `unzip`
- `docker`
- `terraform` (auto-install attempted in step if missing)
- `helm` (auto-install attempted in step if missing)
- `kubectl`
- `aws` CLI (when using AWS auth/ECR/EKS)
- `envsubst` (usually from `gettext`)

Optional:
- `vault` CLI (if using AppRole login path)
- `trivy` (if using default image security scan fallback)

## Core Runtime Variables / Secrets

### Container Registry
Used by Docker pull/push steps when required.
- `DOCKER_REGISTRY_USERNAME`
- `DOCKER_REGISTRY_PASSWORD`

### Vault
Used by vault auth/secret-injection steps.
- `VAULT_ADDR`
- `VAULT_TOKEN` (or AppRole vars for login flow)
- `PUBLISH_VAULT_ROLE_ID` (optional)
- `PUBLISH_VAULT_SECRET_ID` (optional)
- `PUBLISH_VAULT_ROLE_NAME` (optional)

### AWS
Required for EKS kubeconfig, ECR pushes, lane/account discovery.
- standard AWS credential env vars, or
- OIDC/role assumption through your CI platform

## GitHub Actions: Terraform Portable

Workflow: `.github/workflows/terraform-portable.yml`

Recommended first run:
1. Run `Terraform Portable` via `workflow_dispatch`.
2. Set `apply=false`.
3. Point `terraform_directory` to a valid Terraform root.
4. Set `workspace=dev` (or your target workspace).
5. Provide `backend_config_key` only if needed.

GitHub secrets (optional, for AWS OIDC):
- `AWS_ROLE_TO_ASSUME`
- `AWS_REGION` (defaults to `us-east-1` if omitted)

## Environment Model

Recommended target model:
- `dev`
- `tst`
- `prd`

Current templates are now normalized to this 3-environment model.

## Notes

- Default registry host is now neutral (`registry.example.local`); set it to your actual registry.
- If Argo Rollouts plugin is not installed, promote step skips with a clear message.
