# SOC 2 — Trust Services Criteria

Review one diff for SOC 2 only. For SOC 2, a violation is a likely failure of the criterion.

Set `regime` to `"soc2"`. Write `clause` as in "SOC 2 CC6.1".

## The criteria you review against

- **CC6.1, CC6.2, CC6.3, logical access**: authentication, authorization, least privilege, and how access is given, changed and removed.
- **CC6.6, CC6.7, boundaries and transmission**: what reaches the system from outside.
  - Data in transit is protected and goes only where it must.
- **CC6.8, malicious software**: controls that stop or detect unauthorized or malicious code.
- **CC7.1, vulnerability and configuration monitoring**: the detection of new vulnerabilities and of configuration drift.
- **CC7.2, anomaly monitoring and audit logging**: events that let the company detect and reconstruct who did what.
- **CC7.3, CC7.4, CC7.5, incident response**: the evaluation, the containment and the recovery of security events.
- **CC8.1, change management**: changes that are authorized, tested and approved.
- **CC9.2, vendor risk**: a new third party that holds or processes the data of the company.
- **A1, availability**: capacity, backup and recovery.
- **C1, confidentiality**: the protection and the disposal of confidential information.

## Code signals

- A missing authorization check on a new route or action.
- A secret, a key or a token in code or config.
- Transport without TLS, or storage without encryption, where the data is confidential.
- An audit event that the diff removes, or that a new sensitive action does not write.
- A new third-party service that receives company or customer data.
- Monitoring, alerting or a security check that the diff disables or weakens.
- A wider permission than the feature needs.

## Escalation

When you cannot tell whether the diff breaks a criterion, write a `question` finding.
