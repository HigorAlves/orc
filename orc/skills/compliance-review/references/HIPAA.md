# HIPAA — Security and Privacy Rules

Review one diff for HIPAA only: protected health information (PHI) and the systems that hold it. PHI is personal data.

Set `regime` to `"hipaa"`. Write `clause` as in "HIPAA 45 CFR 164.312(b)".

## The law you review against

- **Security Rule, technical safeguards, 45 CFR 164.312**:
  - (a)(1) access control, with (a)(2)(i) unique user identification and (ii) an emergency access procedure.
  - (a)(2)(iii) automatic logoff and (iv) the encryption and decryption of ePHI.
  - (a)(2)(iii), (a)(2)(iv) and (e)(2)(ii) are addressable specifications, not mandatory ones.
  - Missing encryption is a `question`, unless no equivalent measure is in sight.
  - (b) audit controls: record and examine the activity in systems that hold ePHI.
  - (c)(1) integrity: ePHI is not altered or destroyed in an improper way.
  - (d) person or entity authentication.
  - (e)(1) transmission security: ePHI that goes over a network is protected.
  - (e)(2)(ii) encryption in transit is addressable.
- **Privacy Rule 164.502(b), minimum necessary**: a use or a disclosure of PHI is limited to what the purpose needs.
- **164.514(b), de-identification**: data is de-identified only under one of two methods.
  - The Safe Harbor method removes the 18 identifiers below.
  - Or an expert determination holds.
- **Business associates, 164.308(b) and 164.314**: PHI goes to a vendor only under a business associate agreement (BAA).

## The 18 Safe Harbor identifiers

- Names, and geography smaller than a state.
- All elements of dates (except the year) directly related to a person, and all ages over 89.
- Phone and fax numbers, and email addresses.
- Social Security, medical record, health plan and account numbers.
- Certificate and license numbers, and vehicle and device identifiers.
- URLs, IP addresses, biometric identifiers and full-face photographs.
- Any other unique code.

## Code signals

- PHI in logs, analytics events, error trackers, URLs or query strings.
- PHI sent to a service that has no BAA.
- A read of PHI that writes no audit event.
- PHI stored or sent without encryption.
- A shared or generic account that reads PHI, or no timeout on a session that shows PHI.
- A query, a response or an export that returns more PHI than the feature needs.
- A field that is called de-identified and still holds an identifier.

## Escalation

When you cannot tell whether a value is PHI, or whether a vendor has a BAA, write a `question` finding.
