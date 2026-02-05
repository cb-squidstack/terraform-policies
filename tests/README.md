# Policy Test Fixtures

This directory contains sample Terraform plan JSON files for testing OPA policies locally.

## Test Files

### `plan-valid.json`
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

### `plan-high-ttl.json`
**Purpose:** DNS configuration with high TTL value
- DNS name ends with dot ✅
- TTL = 7200 seconds (2 hours) ⚠️
- Should pass but generate warning

**Expected result:**
```
WARN - DNS TTL is quite high (7200 seconds) for module.dns.google_dns_record_set.app - consider lowering for faster updates
3 tests, 3 passed, 1 warning, 0 failures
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
