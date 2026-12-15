# Breach notification

Disclosed from `orc:postmortem-writing`. Read it when an incident exposed personal data.

List each notification deadline and who must be told. State the deadlines and the clocks as they are given. Give no legal conclusion. The person and their counsel decide.

## Regimes

| Regime | Who must be told | Deadline |
|---|---|---|
| GDPR | The supervisory authority (Art. 33). If the risk to people is high, also the people themselves (Art. 34). | 72 hours, to the authority |
| LGPD | The ANPD and the data subjects (Art. 48). | 3 working days, under Res. CD/ANPD 15/2024 |
| HIPAA | The individuals (164.404) and HHS (164.408). When more than 500 residents of a state are affected, also prominent media in that state (164.406). | — |
| US state laws | The affected residents and, where the statute requires it, the attorney general. | Varies by state. Check the state law. |

NOTE: some state deadlines are shorter than the clock shown. Vermont's preliminary notice to its attorney general is due within 14 business days.

## Processor first

The company can process the data for a customer: as a GDPR processor, an LGPD operador or a HIPAA business associate (164.410). Then the company tells the customer first.

## Section in the postmortem

```markdown
## Breach notification

| Regime | Who must be told | Deadline | Clock starts | Status |
|---|---|---|---|---|
| GDPR | Supervisory authority | 72 hours | <time, as the facts give it> | <sent / open> |
```

Add one row per regime that applies. Leave a cell blank when the facts do not give it.
