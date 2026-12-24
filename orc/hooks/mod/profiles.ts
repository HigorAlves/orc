// model_profile: which model each orc agent runs on when the Agent call gave
// none. `balanced` keeps the agents' frontmatter (the floor every profile falls
// back to); `quality` steps investigators/reviewers up; `economy` steps down.
// Model only — effort stays in frontmatter. An explicit per-call model (an
// escalation re-dispatch) always wins.

export type Profile = 'balanced' | 'quality' | 'economy'

const QUALITY: Record<string, string> = {
  'orc-debug-investigator': 'best', // Fable where available, else Opus: investigate-before-acting root cause
  'orc-pr-reviewer': 'opus',
  'orc-ci-investigator': 'opus',
  'orc-test-designer': 'opus',
  'orc-test-writer': 'opus',
  'orc-code-fixer': 'sonnet',
  'orc-reply-drafter': 'sonnet',
  'orc-migration-reviewer': 'opus',
  'orc-iac-reviewer': 'opus',
  'orc-supply-chain-reviewer': 'opus',
  'orc-privacy-reviewer': 'opus',
  'orc-patterns-reviewer': 'opus',
  'orc-design-spec-writer': 'opus',
  'orc-a11y-auditor': 'opus',
  'orc-video-critic': 'sonnet',
  'orc-docs-keeper': 'sonnet',
  'orc-release-writer': 'sonnet',
  'orc-status-writer': 'sonnet',
  'orc-vuln-triager': 'sonnet',
  'orc-access-reviewer': 'opus',
}

const ECONOMY: Record<string, string> = {
  'orc-debug-investigator': 'sonnet',
  'orc-jira-architect': 'sonnet',
  'orc-prd-analyzer': 'sonnet',
  'orc-refactor-architect': 'sonnet',
  'orc-security-reviewer': 'sonnet',
  'orc-stack-analyzer': 'sonnet',
  'orc-env-provisioner': 'haiku',
  'orc-verifier': 'sonnet',
  'orc-second-opinion': 'sonnet',
  'orc-compliance-reviewer': 'sonnet',
  'orc-parity-reviewer': 'sonnet',
  'orc-demo-recorder': 'haiku',
  'orc-access-reviewer': 'haiku',
}

export function parseProfile(value: unknown): Profile {
  return value === 'quality' || value === 'economy' ? value : 'balanced'
}

// `orc:orc-implementer` and `orc-implementer` name the same agent.
export function modelFor(profile: Profile, subagentType: string): string | undefined {
  const name = subagentType.replace(/^orc:/, '')
  if (profile === 'quality') return QUALITY[name]
  if (profile === 'economy') return ECONOMY[name]
  return undefined
}
