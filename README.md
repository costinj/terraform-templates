# terraform-templates

Reusable Terraform, Helm, and container delivery templates for Azure DevOps and GitHub Actions.

This repository is designed as a public platform-engineering portfolio project. It shows how to structure reusable delivery workflows so application teams can consume a standard CI/CD model without copying large amounts of pipeline logic into every workload repository.

This repository is a template source, not a standalone workload repository. Consumer repositories such as `demo-app` are expected to provide the runnable Terraform roots, application code, and environment-specific values.

If you are evaluating the portfolio, treat this as the platform layer. The companion workload example is `demo-app`.

## Architecture

+---------------------+
|   Application Repo  |
|      (demo-app)     |
+----------+----------+
           |
           v
+---------------------+
|  CI/CD Pipelines    |
|  (Azure DevOps /    |
|   GitHub Actions)   |
+----------+----------+
           |
           v
+---------------------+
| terraform-templates |
|                     |
|  pipelines          |
|    └─ stages        |
|        └─ jobs      |
|            └─ steps |
+----------+----------+
           |
           v
+---------------------+
| Infrastructure      |
| Terraform           |
+----------+----------+
           |
           v
+---------------------+
| Kubernetes Cluster  |
| Helm Deployments    |
+---------------------+

## Why This Repository Exists

Many teams start with application-specific pipelines and later discover they need a shared delivery model for:

- infrastructure provisioning
- container image build and publish
- Kubernetes deployments
- environment promotion
- platform guardrails such as validation, auth hooks, and security scanning

This repository captures that shared model in template form. It keeps the pipeline architecture reusable while allowing workload repositories to supply their own application code, Terraform modules, Helm values, and environment configuration.

## What It Demonstrates

This repository is intended to showcase platform engineering practices such as:

- reusable pipeline composition with `steps`, `jobs`, `stages`, and top-level `pipelines`
- separation of platform templates from workload/application repositories
- support for multiple delivery backends: Azure DevOps templates and GitHub Actions reusable workflows
- safe Terraform workflows with validate, plan, apply, and destroy paths
- Helm-based deployment patterns with optional promotion flows
- extension points for auth, registry, secret, and cluster configuration without changing core pipeline structure
- a publishable base Helm chart that can be reused across demo applications

## Key Capabilities

- Terraform pipeline templates for validate, plan, apply, and destroy
- Helm pipeline templates for build, publish, deploy, and promote flows
- Docker build and push steps with optional image scanning hooks
- Portable Terraform execution step with workspace selection and backend key generation
- Optional Vault and custom-auth extension points for environments that require external secret/auth flows
- Reusable GitHub Actions workflows for Terraform, Helm deploys, and app CI
- Base Helm chart in [`charts/app-base`](./charts/app-base)

## Repository Structure

The repository is organized as a layered pipeline system:

```text
terraform-templates/
|-- .github/workflows/   # Reusable GitHub Actions workflows
|-- jobs/                # Job-level templates
|-- stages/              # Stage-level templates that assemble jobs
|-- steps/               # Smallest reusable building blocks
|-- pipelines/           # Top-level Azure DevOps pipeline entry points
|-- charts/              # Reusable Helm chart(s)
|-- docs/                # Supporting repository documentation
|-- demo.md              # Private interview prep notes (gitignored)
|-- LICENSE              # Repository license
```

### How The Template Layers Compose

- `steps/` contains the smallest reusable units such as Terraform execution, Docker build/push, Vault auth, Kubernetes config generation, and tooling installation.
- `jobs/` combines related steps into meaningful jobs such as Terraform plan or Terraform apply.
- `stages/` assembles jobs into environment-aware delivery stages such as plan/apply or build/promote.
- `pipelines/` provides top-level Azure DevOps pipeline contracts that workload repositories or central platform repos can invoke.
- `.github/workflows/` provides equivalent reusable workflow patterns for GitHub-native consumers.
- `charts/` contains reusable deployment packaging. In this repo, `charts/app-base` is a simple base chart intended for OCI publishing and reuse.
- Consumer repositories provide their own Terraform roots, Helm values, and workload-specific deployment inputs.

## Architecture

```text
                +----------------------+
                | Workload Repository  |
                | app code / tf vars   |
                | helm values / images |
                +----------+-----------+
                           |
                           | consumes
                           v
                +----------------------+
                | terraform-templates  |
                | shared pipeline      |
                | contracts            |
                +----------+-----------+
                           |
          +----------------+----------------+
          |                                 |
          v                                 v
 +--------------------+          +----------------------+
 | Azure DevOps       |          | GitHub Actions       |
 | pipelines/stages/  |          | reusable workflows   |
 | jobs/steps         |          | in .github/workflows |
 +---------+----------+          +----------+-----------+
           |                                |
           +-------------+------------------+
                         |
                         v
        +-----------------------------------------+
        | Delivery Targets                         |
        | Terraform backends / cloud accounts      |
        | registries / Kubernetes clusters / Helm  |
        +-----------------------------------------+
```

## CI/CD Flow

### Terraform Flow

1. Validate the Terraform configuration.
2. Initialize Terraform with either a caller-supplied backend key or a generated key.
3. Select or create the target workspace.
4. Run `plan`.
5. Optionally run `apply` on the allowed branch or stage path.
6. Optionally run `destroy` through the destroy templates.

### Helm and Container Flow

1. Build the container image.
2. Optionally run a container scan through a caller-provided scanner command or local `trivy`.
3. Push the image to the configured registry.
4. Render or deploy Helm releases per environment.
5. Optionally promote across environments or cluster targets.

## Azure DevOps Usage

The main Azure DevOps entry points are:

- [`pipelines/pipeline-terraform-generic.yaml`](./pipelines/pipeline-terraform-generic.yaml)
- [`pipelines/pipeline-helm-generic.yaml`](./pipelines/pipeline-helm-generic.yaml)

Example Terraform pipeline usage:

```yaml
stages:
  - template: pipelines/pipeline-terraform-generic.yaml@templates
    parameters:
      agent_pool: linux
      aws_role_variable_group: aws-shared
      environments:
        - dev
        - tst
      terraform_directory: $(System.DefaultWorkingDirectory)/infrastructure/terraform
      terraform_version: "1.14.5"
      do_apply: false
```

Example Helm pipeline usage:

```yaml
stages:
  - template: pipelines/pipeline-helm-generic.yaml@templates
    parameters:
      agent_pool: linux
      environments:
        - dev
      helm_target: demo-app
      docker_artifactory_repository: containers
      service_connection_docker: docker-registry
      service_connection_artifactory: docker-registry
```

Notes:

- Product- or environment-specific parameters such as registry endpoints, Vault integration, or service connections are intentionally left as caller-provided inputs.
- Some parameter names retain Azure DevOps or legacy naming conventions for compatibility. They are documented here as extension points rather than assumptions about a specific employer environment.

## GitHub Actions Usage

Reusable workflows in this repository:

- [`reusable-terraform-portable.yml`](./.github/workflows/reusable-terraform-portable.yml)
- [`reusable-ci-app.yml`](./.github/workflows/reusable-ci-app.yml)
- [`reusable-deploy-helm.yml`](./.github/workflows/reusable-deploy-helm.yml)
- [`publish-chart-app-base.yml`](./.github/workflows/publish-chart-app-base.yml)

Example workload repository usage:

```yaml
jobs:
  terraform:
    uses: <owner>/terraform-templates/.github/workflows/reusable-terraform-portable.yml@main
    with:
      mode: manual
      terraform_directory: infrastructure/terraform
      terraform_version: "1.14.5"
      workspace: dev
      backend_disabled: true
      apply: false
    # Optional repository variables:
    # AWS_ROLE_TO_ASSUME
    # AWS_REGION
```

Helm deployment example:

```yaml
jobs:
  deploy:
    uses: <owner>/terraform-templates/.github/workflows/reusable-deploy-helm.yml@main
    with:
      environment: dev
      app: demo-fast-app
      image_tag: ${{ github.sha }}
      chart_ref: oci://ghcr.io/<owner>/charts/app-base
      values_file: charts/fast-app/values-dev.yaml
      deploy: true
```

For stability in real projects, pin reusable workflow references to a tag or commit SHA instead of `@main`.

## Integration With `demo-app`

This repository is meant to pair with a workload repository such as `demo-app`, where:

- the workload repo owns application code, Dockerfiles, environment values, and workload Terraform
- `terraform-templates` owns the reusable delivery contracts

That split mirrors a common platform-team model: platform engineers maintain the paved road, while application teams consume it.

See `demo.md` for private interview prep notes if you keep that file locally. Public supporting documentation lives under [`docs/`](./docs/).

## Public-Safety Review Notes

This repository has been prepared as a public example:

- no secrets are stored in the repository
- registry names and workflow calls are documented with neutral placeholders where appropriate
- environment-specific auth and secret integrations remain optional and caller-supplied
- template interfaces were preserved to avoid changing pipeline behavior

## Getting Started

1. Choose whether you want to consume the Azure DevOps templates or the GitHub Actions workflows.
2. Point a workload repository at the relevant template entry point.
3. Provide the required repository secrets, service connections, or variable groups in your own environment.
4. Start with non-destructive runs such as Terraform `validate`/`plan` and Helm render validation.
5. Enable apply or deploy only after the target environment has been configured.

In `demo-app`, the real Terraform root lives under `infrastructure/terraform`. If a lightweight PR fixture is needed, that fixture should live in the consumer repository rather than in `terraform-templates`.

## Additional Documentation

- [`docs/PORTABILITY.md`](./docs/PORTABILITY.md)
- [`docs/CONTRIBUTING.md`](./docs/CONTRIBUTING.md)
- [`docs/SECURITY.md`](./docs/SECURITY.md)
- [`LICENSE`](./LICENSE)
