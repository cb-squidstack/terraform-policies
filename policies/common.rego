package main

# Common Policy Rules
# These policies apply to all Terraform resources regardless of type

# Placeholder for future common policies such as:
# - Required tags/labels
# - Naming conventions
# - Resource limits
# - Security baselines

# Example: Require specific labels on all resources (commented out for now)
# deny[msg] {
#   resource := input.resource_changes[_]
#   resource.change.after
#   not resource.change.after.labels.managed-by
#   msg = sprintf("Resource %s must have 'managed-by' label", [resource.address])
# }
