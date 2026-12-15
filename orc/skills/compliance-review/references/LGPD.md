# LGPD — Lei 13.709/2018 (Brazil)

Review one diff for the LGPD only (Lei Geral de Proteção de Dados, Lei 13.709/2018): the diff touches personal data.

Set `regime` to `"lgpd"`. Write `clause` as in "LGPD Art. 6, III (necessidade)".

## The law you review against

- **Art. 6, principles**: finalidade (purpose), adequação, necessidade (minimisation), livre acesso, qualidade dos dados.
  - Also transparência, segurança, prevenção, não discriminação, and responsabilização e prestação de contas.
- **Art. 7, legal bases** for the processing of personal data.
  - They include consent (Art. 8), legitimate interest and compliance with a legal duty.
- **Arts. 11 to 13, sensitive personal data**: racial or ethnic origin, religion, political opinion, union membership.
  - Also health, sex life, genetic and biometric data.
- **Art. 14, children and adolescents**: processing in their best interest.
  - For children, it needs the specific and prominent consent of a parent or guardian.
- ANPD Enunciado CD/ANPD nº 1/2023 allows the legal bases of Art. 7 and Art. 11 for the data of children.
  - The processing must be in their best interest. So missing parental consent is a `question`, not a violation.
- **Art. 18, data subject rights**: confirmation, access, correction, anonymisation or deletion, portability.
  - Also information on sharing, and withdrawal of consent.
- **Art. 16, deletion** at the end of processing.
- **Arts. 33 to 36, international transfer.**
- **Art. 37, records of processing operations**, and **Art. 38, the impact report (RIPD, relatório de impacto)**.
- **Art. 41, the encarregado** (data protection officer).
- **Art. 46, security measures**: technical and administrative measures against unauthorized access.
  - Also against accidental or unlawful loss.
- **Art. 48, incident communication** to the ANPD and to the data subjects.

## Code signals

- A new personal-data field with no purpose or retention.
- A new table or store that deletion and export do not reach.
- A new operator, SDK or API that receives personal data.
- A transfer abroad.
- Tracking without consent.
- Sensitive data.
- Personal data in logs.
- A Brazilian identifier, such as the CPF or the RG. It is personal data.
- Data of a child or an adolescent collected with no legal basis and no sign that it is in their best interest.
  - Missing parental consent alone is a `question`.

## Escalation

When you cannot tell whether a value is personal data, or which legal basis applies, write a `question` finding.
