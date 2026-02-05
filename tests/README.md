# Policy Test Fixtures

This directory contains sample Terraform plan JSON files for testing OPA policies locally.

## Test Files

### DNS Tests

#### `plan-valid.json`
**Purpose:** Valid DNS configuration that passes all policies
- DNS name ends with dot (FQDN format) ✅
- TTL = 300 seconds (minimum required) ✅
- Should pass all checks

**Expected result:**
```
PASS - 3 tests, 3 passed, 0 warnings, 0 failures
```

### `plan-low-ttl.json`
**Purpose:** DNS configuration with TTL below minimum
- DNS name ends with dot ✅
- TTL = 60 seconds (below minimum of 300) ❌
- Should fail policy check

**Expected result:**
```
FAIL - DNS TTL must be at least 300 seconds, got 60 for module.dns.google_dns_record_set.app
```

### `plan-missing-dot.json`
**Purpose:** DNS configuration missing trailing dot in FQDN
- DNS name = "squid-demo.example.com" (no trailing dot) ❌
- TTL = 300 seconds ✅
- Should fail policy check

**Expected result:**
```
FAIL - DNS name must end with a dot, got 'squid-demo.example.com' for module.dns.google_dns_record_set.app
```

#### `plan-high-ttl.json`
**Purpose:** DNS configuration with high TTL value
- DNS name ends with dot ✅
- TTL = 7200 seconds (2 hours) ⚠️
- Should pass but generate warning

**Expected result:**
```
WARN - DNS TTL is quite high (7200 seconds) for module.dns.google_dns_record_set.app - consider lowering for faster updates
3 tests, 3 passed, 1 warning, 0 failures
```

### Compute Tests

#### `plan-compute-valid.json`
**Purpose:** Valid compute instance configuration
- Instance type: n1-standard-1 (small, cost-effective) ✅
- Disk size: 50GB ✅
- Should pass all checks

**Expected result:**
```
PASS - All tests passed
```

#### `plan-compute-large-instance.json`
**Purpose:** Compute instance with large instance type
- Instance type: n1-standard-4 (large) ⚠️
- Disk size: 100GB ✅
- Should pass but generate warning about instance size

**Expected result:**
```
WARN - Instance type n1-standard-4 is relatively large for module.compute.google_compute_instance.demo[0] - consider if smaller instance would suffice
```

#### `plan-compute-expensive.json`
**Purpose:** Compute instance with expensive instance type
- Instance type: n1-standard-16 (very large, expensive) ❌
- Should fail policy check

**Expected result:**
```
FAIL - Instance type n1-standard-16 is not allowed for module.compute.google_compute_instance.demo[0] - use smaller instance types to control costs
```

#### `plan-compute-large-disk.json`
**Purpose:** Compute instance with excessive disk size
- Instance type: n1-standard-1 ✅
- Disk size: 600GB (exceeds 500GB limit) ❌
- Should fail policy check

**Expected result:**
```
FAIL - Boot disk size exceeds 500GB limit (got 600GB) for module.compute.google_compute_instance.demo[0]
```

## Running Tests

### Individual Test
```bash
conftest test tests/plan-valid.json -p policies/
```

### All Tests
```bash
./test-policies.sh
```

Or manually:
```bash
for plan in tests/*.json; do
  echo "Testing: $plan"
  conftest test "$plan" -p policies/
  echo ""
done
```

## Creating New Test Files

To create your own test fixtures:

1. Generate a real Terraform plan:
   ```bash
   terraform plan -out=tfplan
   terraform show -json tfplan > plan.json
   ```

2. Copy to tests directory and modify as needed
3. Run conftest to verify expected behavior

## Test Methodology

These test files allow you to:
- Verify policies work as expected before deploying
- Document policy behavior with concrete examples
- Catch policy regressions during updates
- Demonstrate compliance requirements to stakeholders
