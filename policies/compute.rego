package main

# Compute Instance Policy Rules
# These policies enforce compute instance standards for GCP

# Deny overly large instance types to control costs
deny[msg] {
  resource := input.resource_changes[_]
  resource.type == "google_compute_instance"

  # List of prohibited expensive instance types
  expensive_types := ["n1-standard-8", "n1-standard-16", "n1-standard-32", "n1-standard-64", "n1-highmem-16", "n1-highmem-32", "n1-highmem-64"]
  resource.change.after.machine_type == expensive_types[_]

  msg = sprintf("Instance type %s is not allowed for %s - use smaller instance types to control costs", [resource.change.after.machine_type, resource.address])
}

# Deny excessive disk sizes
deny[msg] {
  resource := input.resource_changes[_]
  resource.type == "google_compute_instance"

  # Check boot disk size
  boot_disk := resource.change.after.boot_disk[_]
  boot_disk.initialize_params[_].size > 500

  msg = sprintf("Boot disk size exceeds 500GB limit (got %dGB) for %s", [boot_disk.initialize_params[_].size, resource.address])
}

# Warn if instance type is large (but not denied)
warn[msg] {
  resource := input.resource_changes[_]
  resource.type == "google_compute_instance"

  # List of large instance types that generate warnings
  large_types := ["n1-standard-4", "n1-standard-8", "n1-highmem-4", "n1-highmem-8"]
  resource.change.after.machine_type == large_types[_]

  msg = sprintf("Instance type %s is relatively large for %s - consider if smaller instance would suffice", [resource.change.after.machine_type, resource.address])
}

# Warn if disk size is large
warn[msg] {
  resource := input.resource_changes[_]
  resource.type == "google_compute_instance"

  # Check boot disk size
  boot_disk := resource.change.after.boot_disk[_]
  size := boot_disk.initialize_params[_].size
  size > 200
  size <= 500

  msg = sprintf("Boot disk size is quite large (%dGB) for %s - consider if smaller disk would suffice", [size, resource.address])
}
