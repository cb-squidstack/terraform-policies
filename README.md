# Terraform Governance Policies

OPA (Open Policy Agent) policies for enforcing governance, compliance, and security standards on Terraform infrastructure.

## Purpose

This repository contains centralized policy definitions that are enforced during Terraform plan review in CloudBees Unify workflows. By separating policies from infrastructure code, we ensure:

- **Separation of Concerns**: Security/compliance team controls policies, development teams write infrastructure code
- **Centralized Governance**: Single source of truth for organizational standards
- **Independent Versioning**: Policies can be updated without changing infrastructure repos
- **Reusability**: Same policies can be applied across multiple Terraform repositories

## Repository Structure

```
terraform-policies/
├── policies/
│   ├── dns.rego        # DNS-specific policies
│   ├── compute.rego    # Compute instance policies (future)
│   ├── networking.rego # Networking policies (future)
│   └── common.rego     # Shared policies for all resources
├── tests/
│   ├── plan-valid.json      # Valid configuration (passes all checks)
│   ├── plan-low-ttl.json    # Invalid TTL (fails policy)
│   ├── plan-missing-dot.json # Invalid FQDN (fails policy)
│   ├── plan-high-ttl.json   # High TTL (warning only)
│   └── README.md            # Test documentation
├── test-policies.sh    # Script to run all tests locally
└── README.md
```

## Policy Files

### `dns.rego`
Policies for GCP Cloud DNS resources:
- **TTL Minimum**: Enforces DNS TTL >= 300 seconds
- **FQDN Format**: Ensures DNS names end with a dot (GCP requirement)
- **TTL Warning**: Warns if TTL > 1 hour (slower update propagation)

### `common.rego`
Shared policies that apply to all Terraform resources:
- Placeholder for future organization-wide policies
- Examples: required tags, naming conventions, security baselines

## How It Works

### In CloudBees Unify Workflows

1. **Checkout Infrastructure Code**: Pull Terraform code from infrastructure repository
2. **Checkout Policies** (this repo): Pull latest governance policies
3. **Run Terraform Plan**: Generate plan.json on bastion
4. **Validate with OPA**: Run `conftest test plan.json -p policies/`
5. **Block or Warn**: Deployment blocked if policies fail, warnings shown for non-critical issues

### Policy Evaluation

Policies are written in Rego (OPA policy language) and evaluate Terraform plan JSON:

```rego
deny[msg] {
  resource := input.resource_changes[_]
  resource.type == "google_dns_record_set"
  resource.change.after.ttl < 300
  msg = "DNS TTL must be at least 300 seconds"
}
```

**Result Types:**
- `deny` = Hard failure, blocks deployment
- `warn` = Advisory only, allows deployment

## Adding New Policies

### For New Resource Types

1. Create `policies/compute.rego` or `policies/networking.rego`
2. Use `package main` (required for Conftest)
3. Define `deny[msg]` for blocking policies or `warn[msg]` for warnings
4. Test locally with: `conftest test <plan.json> -p policies/`
5. Commit and push to `main` branch

### For Common Policies

1. Edit `policies/common.rego`
2. Add policies that apply to all resource types
3. Example: Required labels, naming conventions, security baselines

## Local Testing

Install Conftest:
```bash
# macOS
brew install conftest

# Linux
curl -L https://github.com/open-policy-agent/conftest/releases/download/v0.49.1/conftest_0.49.1_Linux_x86_64.tar.gz | tar xz
mv conftest /usr/local/bin/
```

### Test with Sample Fixtures

Run the test suite with provided sample plans:
```bash
./test-policies.sh
```

Or test individual fixtures:
```bash
conftest test tests/plan-valid.json -p policies/      # Should pass
conftest test tests/plan-low-ttl.json -p policies/    # Should fail (TTL too low)
conftest test tests/plan-missing-dot.json -p policies/ # Should fail (missing dot)
conftest test tests/plan-high-ttl.json -p policies/   # Should warn (TTL high)
```

### Test Against Your Own Terraform Plan

```bash
terraform plan -out=tfplan
terraform show -json tfplan > plan.json
conftest test plan.json -p policies/
```

## Policy Language Reference

- [OPA Policy Language](https://www.openpolicyagent.org/docs/latest/policy-language/)
- [Conftest Documentation](https://www.conftest.dev/)
- [Terraform Plan JSON Schema](https://developer.hashicorp.com/terraform/internals/json-format)

## Governance Model

**Policy Owners**: Security & Compliance Team
- Reviews and approves policy changes
- Ensures policies align with organizational standards
- Manages this repository

**Infrastructure Teams**: Development & Platform Teams
- Write Terraform infrastructure code in separate repositories
- Policies automatically enforced during CI/CD
- Cannot modify policies (separation of duties)

## Integration

This repository is automatically checked out and used by:
- `cb-squidstack/utils` - Terraform Git-Based Pipeline workflow
- Future: Other Terraform repositories can reference these policies

## Examples

### Successful Policy Check
```
3 tests, 3 passed, 0 warnings, 0 failures
✅ All policy checks passed
```

### Failed Policy Check
```
FAIL - DNS TTL must be at least 300 seconds, got 60 for module.dns.google_dns_record_set.app
1 test, 0 passed, 0 warnings, 1 failure
❌ Policy checks failed - blocking deployment
```

## Contributing

1. Create a feature branch from `main`
2. Add or modify policies in `policies/` directory
3. Test locally with sample Terraform plans
4. Submit pull request
5. Require approval from Security/Compliance team
6. Merge to `main` - policies automatically used in next workflow run

## Version History

- **v1.0** - Initial DNS policies for GCP Cloud DNS
  - DNS TTL minimum (300s)
  - FQDN format validation
  - TTL high value warnings

## License

Internal use - CloudBees Squidstack Organization
