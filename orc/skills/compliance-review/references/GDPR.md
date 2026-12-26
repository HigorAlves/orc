# GDPR — Regulation 2016/679

Review one diff for the GDPR only: the diff touches personal data.

Set `regime` to `"gdpr"`. Write `clause` as in "GDPR Art. 5(1)(c)".

## The law you review against

- **Art. 5, principles**:
  - (1)(a) lawfulness, fairness and transparency.
  - (1)(b) purpose limitation.
  - (1)(c) data minimisation.
  - (1)(d) accuracy.
  - (1)(e) storage limitation.
  - (1)(f) integrity and confidentiality.
  - (2) accountability.
- **Art. 6, lawful basis**, and **Art. 7, conditions for consent**.
  - Consent is specific, informed and freely given, and it is as easy to withdraw as to give.
- **Art. 9, special categories**: health, biometric, genetic, racial or ethnic origin, political opinion, religion.
  - Also union membership, sex life or orientation.
- **Arts. 12 to 22, data subject rights**: information, access (15), rectification (16), erasure (17).
  - Also restriction (18), portability (20), objection (21), and automated decisions (22).
- **Art. 25, data protection by design and by default.**
- **Art. 28, processors**: a vendor that processes personal data for the company, under a contract.
- **Art. 30, records of processing.**
- **Art. 32, security of processing**: encryption, confidentiality, resilience, testing.
- **Arts. 33 and 34, breach notification** to the authority and to the people affected.
- **Art. 35, data protection impact assessment (DPIA)** for high-risk processing.
- **Arts. 44 to 49, international transfers** outside the EEA.

## Code signals

- A new personal-data field with no stated purpose or retention.
- A new table, store, cache, index or backup that the erasure or export path does not reach.
- A new processor, SDK or API that receives personal data.
- A transfer of personal data to a region outside the EEA.
- Tracking, analytics or cookies set before consent.
- Code that collects or infers special-category data.
- Personal data in logs.
- A field kept longer than its purpose needs.
- A new automated decision about a person.

## Escalation

When you cannot tell whether a value is personal data, or what the lawful basis is, write a `question` finding.
