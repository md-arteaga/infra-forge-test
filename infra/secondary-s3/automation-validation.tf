locals {
  executor_validation_revision = "initial"
}

output "executor_validation_revision" {
  description = "Plan-only marker for standing executor validation."
  value       = local.executor_validation_revision
}
