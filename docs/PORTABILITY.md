# Portability Notes

This repository keeps the pipeline architecture stable while allowing callers to adapt it to different environments.

## Design Intent

The templates are opinionated about flow, but not about a single employer environment. They are designed so callers can swap in their own:

- registry endpoints
- auth steps
- cloud credentials
- Kubernetes access method
- Terraform backend configuration
- environment naming conventions

## Important Extension Points

### Terraform

- [`steps/step-terraform-command.yaml`](./steps/step-terraform-command.yaml) handles Terraform installation, init, workspace selection, and command execution.
- Callers can override backend key behavior with `backend_config_key`.
- Callers can insert custom auth behavior with `custom_auth_steps`.

### Docker And Registry

- Docker build and push templates accept caller-provided registry settings.
- Parameter names still include `artifactory` in some places for backward compatibility with the original contract.
- Those names should be read as generic registry inputs, not a requirement to use JFrog Artifactory.

### Secrets And Auth

- Vault-related parameters are optional.
- Custom auth steps can replace the built-in auth path when integrating with another secret or identity system.

### CI/CD Platform

- Azure DevOps consumers can use the templates under `pipelines/`.
- GitHub users can use the reusable workflows under `.github/workflows/`.

Caller repositories are expected to provide their own Terraform roots, Helm values, and workload-specific deployment inputs. This repository provides the reusable delivery contracts, not the deployable workload itself.

## Public Portfolio Scope

For this public version of the repository:

- functionality was preserved
- template contracts were kept intact
- employer-specific assumptions were removed from the documentation
- examples use neutral placeholders such as `<owner>` or caller-provided secrets
