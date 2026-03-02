# Terraform Templates (Portable Trim)

This repo is trimmed to a Terraform + Helm pipeline path with portability hooks for Azure DevOps and GitHub Actions.

## Current Scope

Active templates are focused on:
- Terraform generic plan/apply/destroy flow
- Helm generic build/publish/promote flow
- Optional custom auth/image/kubeconfig hooks for portability

See [PORTABILITY.md](./PORTABILITY.md) for parameter-level details.
See [DEMO_INTEGRATION.md](./DEMO_INTEGRATION.md) for a full end-to-end integration blueprint with `devops-course`.

## GitHub Actions: Terraform

Workflow files:
- `.github/workflows/reusable-terraform-portable.yml` (shared reusable workflow)
- `.github/workflows/terraform-portable.yml` (legacy local variant)

Manual trigger inputs:
- `terraform_directory` (default `publish/terraform`)
- `terraform_version` (default `1.8.5`)
- `workspace` (default `dev`)
- `backend_config_key` (optional)
- `tf_vars` (optional additional args)
- `apply` (default `false`)

## Required/Optional GitHub Configuration

### Required
- Repository must contain a valid Terraform project under your chosen `terraform_directory`.

### Optional (AWS OIDC auth)
Set these repository secrets if you want the workflow to authenticate to AWS:
- `AWS_ROLE_TO_ASSUME`
- `AWS_REGION` (optional; defaults to `us-east-1`)

If these are not set, the workflow still runs but only works for Terraform that does not require AWS auth.

## Reusable Workflows (Shared Model)

Central reusable workflows in this repo:
- `.github/workflows/reusable-ci-app.yml`
- `.github/workflows/reusable-terraform-portable.yml`
- `.github/workflows/reusable-deploy-helm.yml`
- `.github/workflows/publish-chart-app-base.yml` (publishes `charts/app-base` to GHCR OCI)

Workload repositories can call them using:
- `uses: costinj/terraform-templates/.github/workflows/<workflow>.yml@main`

Central base chart:
- `charts/app-base`
- Published to OCI: `oci://ghcr.io/<owner>/charts/app-base`

For production stability, pin to a tag or commit SHA instead of `@main`.

## First Validation Run (Recommended)

1. Open GitHub Actions -> `Terraform Portable` -> `Run workflow`.
2. Set:
- `terraform_directory`: path to a known-valid Terraform root
- `workspace`: `dev`
- `apply`: `false`
3. Leave `backend_config_key` empty for local/backend-default init, or set it explicitly.
4. Run and verify `init`, `validate`, and `plan` succeed.

## Hosting/Services You May Need To Configure Next

Depending on your target deployment path, you may need one or more of:
- Container registry: ACR, GHCR, Harbor, or Artifactory
- Kubernetes cluster: AKS/EKS/k3s/minikube
- Secret backend: Vault or cloud-native alternative
- Terraform remote state backend: S3/AzureRM/etc.

If you tell me your preferred target (for example: `GitHub + ACR + AKS` or `GitHub + Harbor + k3s`), I can wire the next steps directly.
