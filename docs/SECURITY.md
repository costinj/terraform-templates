# Security Policy

## Reporting

Do not open a public issue for suspected secrets exposure or a security-sensitive vulnerability.

Instead, report the issue privately to the repository owner through GitHub security reporting or a private contact channel if one is available.

## Scope

This repository contains reusable CI/CD templates and demo assets. The most important security expectations are:

- do not commit credentials, tokens, kubeconfigs, or Terraform state containing secrets
- keep public examples free of internal endpoints and account identifiers
- treat workflow secrets and service connections as external runtime configuration

## Supported Use

This is a public portfolio/reference repository, not a production service. Security improvements and public-safety cleanups are still encouraged and should be reported responsibly.
