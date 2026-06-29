# Week 18 Security Hardening

## Objective

Week 18 adds production-style security hardening for the Agentic Fraud Decision API.

The focus is on:

- API Gateway-only access
- Cloud Run direct access lockdown
- Secret Manager API key rotation
- Old API key version retirement
- IAM least-privilege validation
- Repeatable security posture validation

## Security Scripts

| Script | Purpose |
|---|---|
| `validate_security_posture.sh` | Validates API Gateway, Cloud Run lockdown, IAM, Secret Manager, API behavior, and BigQuery audit writes |
| `rotate_api_key.sh` | Creates a new API key version, updates Cloud Run to use the latest secret, validates old key rejection and new key success |
| `disable_old_api_key_versions.sh` | Disables older enabled API key versions and keeps only the latest version enabled |

## Security Controls Validated

| Control | Expected Result |
|---|---|
| API Gateway state | `ACTIVE` |
| Direct Cloud Run `/health` | `403` |
| Missing API key | `401` |
| Wrong API key | `403` |
| Valid API key | `200` |
| Fraud decision action | `BLOCK` |
| Cloud Run Invoker | API Gateway service account only |
| Runtime service account | `fraud-decision-api-sa` |
| Enabled API key secret versions | `1` after cleanup |

## Final Secret Version State

After rotation and cleanup:

```text
Version 3 = enabled
Version 2 = disabled
Version 1 = disabled