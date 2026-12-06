# Secondary private S3 bucket

An independent Terraform root for another private bucket in the existing AWS
lab. Use `infra/secondary-s3` as the Terrakube working directory. It does not
manage or replace any existing bucket or the separate `infra/private-s3`
proposal. This repository currently contains no deployed bucket state.

The configuration blocks public access, disables ACLs, enables versioning,
uses an approved existing customer-managed KMS key with S3 Bucket Keys, denies
insecure transport, and guards bucket destruction. It grants no new reader,
writer, cloud role or deployment credential. No additional KMS key, replication,
standby service or object expiration is introduced.

Both `aws_account_id` and `kms_key_arn` are required, without committed defaults.
Set them through the reviewed workspace configuration. Keep credentials, state,
private variable files and saved plans out of this public repository. Verify
the selected key is enabled, symmetric, in the selected account/region and
authorized for the bucket and intended access roles. Confirm the generated
bucket name is available and add approved ownership/cost tags before execution.

Use a separate approved encrypted, versioned, locking backend/state key for
this root. The backend and provider checksums must be supplied through the
reviewed Terrakube/OpenShell execution path. Static formatting and security
scanning are not a Terraform plan or live provider validation. The PR neither
authorizes deployment nor supplies AWS credentials. Review the workspace's
webhook template and enforce plan-only execution before enabling automatic
runs; infrastructure changes require a separately reviewed plan and approval.

Cost if later deployed: no additional fixed KMS-key charge when reusing the
approved key; S3 storage, stored versions, requests, transfer and KMS usage can
still be billed. Version history is retained without automatic deletion.

Access logging is not configured because no approved destination was supplied.
This is a known low-severity static-scanner finding requiring review before
execution; scanner enforcement has not been suppressed. No automatic apply or
deployment workflow is added by this PR.
