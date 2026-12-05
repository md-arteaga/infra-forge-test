# InfraForge source-review lab

Public repository for reviewing infrastructure proposals. The initial proposal
adds a private S3 bucket under `infra/private-s3` on a separate branch.

No GitHub Actions workflow, cloud credential, Terraform backend, automatic
plan/apply, or deployment permission is configured here. A pull request is source
review only. InfraForge's native authoring and publisher acceptance must pass
before a PR can be described as generated through the live MCP workflow.

Changes require human review. Never commit state, saved plans, `.terraform`,
credentials, or private variable files. Terraform execution must use the reviewed
Terrakube/OpenShell execution path after its independent activation gates pass.
