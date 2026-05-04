# claude-code-better-agent-team

> Compatibility-aware orchestration for Claude Code Agent Teams, with planner negotiation, robust meta-prompts, and peer-to-peer specialist collaboration.

[![Claude Code](https://img.shields.io/badge/Claude-Code-7c3aed?style=flat-square&logo=anthropic&logoColor=white)](https://code.claude.com/docs)
[![Agent Teams](https://img.shields.io/badge/agent%20teams-experimental-orange?style=flat-square)](https://code.claude.com/docs/en/agent-teams)
[![Version](https://img.shields.io/badge/version-5.0.0-blue?style=flat-square)](.claude/skills/agent-team/SKILL.md)
[![License](https://img.shields.io/badge/license-MIT-green?style=flat-square)](LICENSE)

## What is this?

A [Claude Code](https://code.claude.com/docs) skill that uses the experimental [Agent Teams](https://code.claude.com/docs/en/agent-teams) feature. Its value is the orchestration layer around Agent Teams: planner negotiation, compatibility-aware meta-prompts, constrained JSON handoff, loop-prevention guidance, and specialist collaboration rules that keep teams coordinated across Claude Code's evolving interface.

```
You: "Review this module for production readiness"

┌──────────────────────────────────────────────┐
│ Main Agent                                   │
│ Neutral task context, no fixed specialists   │
└──────────────────────┬───────────────────────┘
                       │
                       │ Round 1: ask for team design
                       ▼
┌──────────────────────────────────────────────┐
│ Planner                                      │
│ Drafts specialists, synthesizer, criteria    │
└──────────────────────┬───────────────────────┘
                       │
                       │ Round 1 response: proposed plan
                       ▼
┌──────────────────────────────────────────────┐
│ Main Agent                                   │
│ Reviews overlap, missing perspectives, tools │
└──────────────────────┬───────────────────────┘
                       │
                       │ Round 2: feedback or approval
                       ▼
┌──────────────────────────────────────────────┐
│ Planner                                      │
│ Final JSON plan after negotiation            │
└──────────────────────┬───────────────────────┘
                       │ spawn approved team
        ┌──────────────┼──────────────┐
        ▼              ▼              ▼
   ┌──────────┐   ┌──────────┐   ┌──────────┐
   │ Security │↔──│ Architect│↔──│ Quality  │
   └──────────┘   └──────────┘   └──────────┘
        │              │              │
        └──────────────┴──────────────┘
              evidence, disputes, final synthesis
```

## Key Features

- **Planner negotiation** — Main Agent and Planner discuss the team before any specialists are spawned
- **Compatibility-aware meta-prompts** — Prompts account for Agent Teams constraints, tool boundaries, and evolving interfaces
- **Adaptive team structure** — Planner analyzes each task and designs the specialist team, success criteria, and synthesizer
- **Peer-to-peer collaboration** — Specialists discover each other, share findings, and resolve contradictions autonomously
- **Built-in guardrails** — Timeout guidance, message loop limits, and disputed-findings handling
- **Universal specialist meta-prompt** — Domain focus is injected into a robust collaboration protocol
- **Conflict resolution** — Disagreements are documented, not hidden

## Requirements

- Claude Code v2.1.32 or newer
- Agent Teams enabled with `CLAUDE_CODE_EXPERIMENTAL_AGENT_TEAMS=1` (the installer does this)
- A Claude Code environment that supports custom skills in `~/.claude/skills/`

Agent Teams is still experimental. Expect behavior and tool names to change as Claude Code evolves.

## Installation

One command installs the skill and enables Claude Code Agent Teams:

```bash
curl -fsSL https://raw.githubusercontent.com/qcx1919788736-collab/claude-code-better-agent-team/main/install.sh | bash
```

The installer:

- installs the skill to `~/.claude/skills/agent-team`
- backs up `~/.claude/settings.json` if it already exists
- sets `env.CLAUDE_CODE_EXPERIMENTAL_AGENT_TEAMS` to `"1"`

To inspect the script first:

```bash
curl -fsSLO https://raw.githubusercontent.com/qcx1919788736-collab/claude-code-better-agent-team/main/install.sh
less install.sh
bash install.sh
```

Local clone works too:

```bash
git clone https://github.com/qcx1919788736-collab/claude-code-better-agent-team.git
cd claude-code-better-agent-team
./install.sh
```

Set `SKIP_CLAUDE_CONFIG=1` if you only want to copy the skill and edit settings yourself.

## Usage

Restart Claude Code after installation, then run:

```
/agent-team Review the authentication module for production readiness
```

You can also trigger it naturally:

> "I need a comprehensive code review of the payment system — security, performance, and code quality"

## How It Works

### 4-Phase Collaboration Protocol

| Phase | Who | What |
|-------|-----|------|
| **1. Setup** | Main Agent | Creates team, writes neutral task context, spawns planner |
| **2. Design** | Planner + Main Agent | Discuss team structure, specialist scope, and success criteria (1-2 rounds, max 3) |
| **3. Execute** | Specialists | Spawn in parallel, work autonomously, collaborate peer-to-peer |
| **4. Synthesize** | Designated Synthesizer | Collects all findings, produces final report |

### Why a Planner?

Traditional multi-agent workflows often require you to define the team structure upfront. This skill uses a **planner agent** that:

- Analyzes task complexity and domain requirements
- Identifies which perspectives are needed
- Defines clear boundaries between specialists
- Derives success criteria through discussion with the main agent
- Designates who produces the final report

This means the team adapts to each task — you don't have to guess.

### Specialist Autonomy

Once spawned, specialists are fully autonomous:

1. **Discover peers** via team config
2. **Share findings** proactively via SendMessage
3. **Discuss contradictions** — present evidence, work toward resolution
4. **Self-organize** — no micromanagement needed

Message loop prevention is built in: max 5 messages per specialist, don't reply to every message, stop circular discussions.

## When to Use

**Use agent-team when:**
- Task is complex and multi-faceted
- Multiple perspectives improve quality
- Peer review and debate add value
- You're not sure what specialists are needed

**Don't use when:**
- Task is simple or single-domain
- You need fast answers (coordination adds latency)
- Task is strictly sequential with hard dependencies

**Optimal team size:** 3 specialists for most tasks, 4-5 for complex multi-domain work.

## Complete Example

This is the expected flow for a task such as:

```
User: "Review the authentication module for production readiness"
```

The planner might propose:

```json
{
  "specialists": [
    {
      "name": "security",
      "role": "Security analysis",
      "focus": ["OWASP Top 10", "auth bypass vectors", "session management"],
      "coordinates_with": ["architect"],
      "tools": ["Read", "Grep"]
    },
    {
      "name": "architect",
      "role": "Architecture review",
      "focus": ["scalability", "design patterns", "module structure"],
      "coordinates_with": ["security", "quality"],
      "tools": ["Read", "Grep"]
    },
    {
      "name": "quality",
      "role": "Code quality analysis",
      "focus": ["test coverage", "error handling", "maintainability"],
      "coordinates_with": ["architect"],
      "tools": ["Read", "Bash"]
    }
  ],
  "collaboration_pattern": "Share findings proactively, discuss contradictions",
  "synthesizer": "architect",
  "success_criteria": [
    "All security vulnerabilities identified",
    "Architecture scalability assessed",
    "Code quality gaps documented"
  ]
}
```

After approval, specialists work in parallel:

- **Security** finds SQL injection risk → messages Architect
- **Architect** identifies scalability bottleneck → messages Quality
- **Quality** discovers missing test coverage → messages Security
- They discuss, resolve contradictions, share evidence

Architect, as the designated synthesizer, collects the findings and produces the final report with agreed findings, disputed findings, confidence assessments, and recommended actions.

## Advanced Options

The installer manages `~/.claude/settings.json` automatically. Set `SKIP_CLAUDE_CONFIG=1` if you want to install only the skill files.

Claude Code can also run hooks as agent teams create and complete work. For example, use `TeammateIdle` as a lightweight quality gate when a teammate is about to stop:

```json
{
  "hooks": {
    "TeammateIdle": [
      {
        "matcher": "*",
        "hooks": [
          {
            "type": "command",
            "command": "echo \"Teammate is idle; review final output before cleanup\""
          }
        ]
      }
    ]
  }
}
```

## Scaling Guidelines

| Specialists | Use Case | Tradeoff |
|-------------|----------|----------|
| 3 | Most tasks | Minimal overhead, fast convergence |
| 4-5 | Complex multi-domain | More coordination needed |
| 6+ | Avoid | High overhead, diminishing returns |

## Troubleshooting

| Problem | Solution |
|---------|----------|
| Planner timeout (>5 min) | Main agent designs a simple 3-specialist team directly |
| Too many specialists | Ask planner to consolidate to 3-5 |
| Specialists not communicating | Check prompts include "Coordinate with" section |
| No final report | Ensure one specialist is designated as synthesizer |
| Message loop (>20 messages) | Main agent broadcasts stop signal, request finalization |
| Team not converging (>30 min) | Request immediate synthesis, mark unresolved as "disputed" |

## Files

```
.
├── .claude/skills/agent-team/
│   ├── SKILL.md                       # Main skill definition
│   ├── IMPLEMENTATION_GUIDE.md        # Detailed guide with universal specialist template
│   └── IMPLEMENTATION_GUIDE.md.backup # Legacy flat coordinator pattern reference
├── examples/                          # Example prompts and output shapes
├── install.sh                          # One-command installer
├── LICENSE
└── README.md
```

## Contributing

Contributions welcome! Areas where help is needed:

- More example workflows (code review, research, design review)
- Integration with other Claude Code skills
- Improved planner heuristics
- Documentation translations

## License

MIT

## Acknowledgments

Built for [Claude Code](https://code.claude.com/docs) and its experimental Agent Teams feature. This is an independent community skill and is not affiliated with Anthropic.
