# US privacy — state privacy law

Review one diff for US state privacy law only: the CCPA as amended by the CPRA, and the acts of other states. The diff touches personal information of US residents.

Set `regime` to `"us_privacy"`. Write `clause` as in "CCPA Cal. Civ. Code 1798.135" or "Colorado CPA, universal opt-out".

## The law you review against

- **The CCPA as amended by the CPRA, Cal. Civ. Code**:
  - 1798.100: notice at collection, purpose limitation and data minimisation.
  - 1798.105: deletion.
  - 1798.106: correction.
  - 1798.110 and 1798.115: the right to know what is collected, sold or shared.
  - 1798.120: opt-out of the sale or sharing of personal information.
  - 1798.121: the right to limit the use of sensitive personal information.
  - 1798.135: opt-out links, and honoring the Global Privacy Control (GPC) signal.
  - 1798.150: a private right of action for a breach of nonencrypted and nonredacted personal information (1798.150(a)(1)).
- **The acts of other states**:
  - the Virginia VCDPA, the Colorado CPA (with its universal opt-out mechanism) and the Connecticut CTDPA;
  - the Utah UCPA, the Texas TDPSA, the Oregon act, and the others in force.
- Most of these laws share these duties:
  - opt-out of the sale of personal data, of targeted advertising and of profiling;
  - opt-in consent to process sensitive data, in most states other than California;
  - data protection assessments for targeted advertising, sale, profiling and sensitive data;
  - special rules for the data of children and, in some states, of teens.
- The Utah UCPA has no profiling opt-out and no assessments. It uses opt-out, not opt-in, for sensitive data.

## Code signals

- A new advertising or tracking SDK, pixel or tag.
- Personal information shared with a third party.
- Missing opt-out handling, or a GPC or universal opt-out signal that is not honored.
- Sensitive data collected with no consent gate: precise geolocation, health, biometric, financial account.
  - Also government identifiers, race, religion, the data of a child.
- A new store that the deletion path does not reach.
- Personal information stored without encryption.
- Personal information used for a purpose that the notice at collection does not name.

## Escalation

When you cannot tell whether a value is personal information, write a `question` finding. Do the same when you cannot tell whether a recipient is a sale, a share or a service provider.
