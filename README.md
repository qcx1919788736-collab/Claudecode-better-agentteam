# Claude Code Better Agent Team

> A Claude Code skill for running planner-led agent teams on complex review, research, and design tasks.

[![Claude Code](https://img.shields.io/badge/Claude-Code-7c3aed?style=flat-square&logo=anthropic&logoColor=white)](https://code.claude.com/docs)
[![Agent Teams](https://img.shields.io/badge/agent%20teams-experimental-orange?style=flat-square)](https://code.claude.com/docs/en/agent-teams)
[![Version](https://img.shields.io/badge/version-5.0.0-blue?style=flat-square)](.claude/skills/agent-team/SKILL.md)
[![License](https://img.shields.io/badge/license-MIT-green?style=flat-square)](LICENSE)

## What is this?

A [Claude Code](https://code.claude.com/docs) skill that uses the experimental [Agent Teams](https://code.claude.com/docs/en/agent-teams) feature. Instead of manually deciding which agents to spawn, a planner agent analyzes your task, proposes the team structure, and coordinates specialist agents toward a final report.

```
You: "Review this module for production readiness"

          ┌─────────────┐
          │  Main Agent  │  ← You (facilitator)
          └──────┬──────┘
                 │
          ┌──────▼──────┐
          │   Planner    │  ← Designs the team
          └──────┬──────┘
                 │ JSON plan
    ┌────────────┼────────────┐
    ▼            ▼            ▼
┌────────┐ ┌────────┐ ┌────────┐
│Security│ │Architect│ │Quality │  ← Specialists
└───┬────┘ └───┬────┘ └───┬────┘    (autonomous)
    │          │          │
    └──────────┴──────────┘
        Peer-to-peer
       collaboration
```

## Key Features

- **Adaptive team structure** — Planner analyzes each task and designs the optimal specialist team
- **Peer-to-peer collaboration** — Specialists discover each other, share findings, and resolve contradictions autonomously
- **Multi-turn planning** — Main agent and planner discuss until the plan is "good enough"
- **Built-in guardrails** — Timeout guidance, message loop limits, and disputed-findings handling
- **Universal template** — One specialist template works for any domain
- **Conflict resolution** — Disagreements are documented, not hidden

## Requirements

- Claude Code v2.1.32 or newer
- Agent Teams enabled with `CLAUDE_CODE_EXPERIMENTAL_AGENT_TEAMS=1`
- A Claude Code environment that supports custom skills in `~/.claude/skills/`

Agent Teams is still experimental. Expect behavior and tool names to change as Claude Code evolves.

## Installation

### Option A: Install with Git

Download or clone this repository, then run from the repository root:

```bash
./install.sh
```

### Option B: Install with curl

```bash
curl -fsSLO https://raw.githubusercontent.com/qcx1919788736-collab/Claudecode-better-agentteam/main/install.sh
less install.sh
AGENT_TEAM_REPO=qcx1919788736-collab/Claudecode-better-agentteam bash install.sh
```

For a one-line install:

```bash
curl -fsSL https://raw.githubusercontent.com/qcx1919788736-collab/Claudecode-better-agentteam/main/install.sh | AGENT_TEAM_REPO=qcx1919788736-collab/Claudecode-better-agentteam bash
```

You can install from a different branch or tag with `AGENT_TEAM_REF`:

```bash
AGENT_TEAM_REPO=qcx1919788736-collab/Claudecode-better-agentteam AGENT_TEAM_REF=main bash install.sh
```

By default, the installer writes to `~/.claude/skills/agent-team`. Override the base skills directory with `CLAUDE_SKILLS_DIR`.

### Enable agent teams

Add to your `~/.claude/settings.json`:

```json
{
  "env": {
    "CLAUDE_CODE_EXPERIMENTAL_AGENT_TEAMS": "1"
  }
}
```

### Use it

In Claude Code, just describe your task:

```
/agent-team Review the authentication module for production readiness
```

Or trigger it naturally:

> "I need a comprehensive code review of the payment system — security, performance, and code quality"

## How It Works

### 4-Phase Collaboration Protocol

| Phase | Who | What |
|-------|-----|------|
| **1. Setup** | Main Agent | Creates team, writes context document, spawns planner |
| **2. Design** | Planner + Main Agent | Discuss team structure (1-2 rounds, max 3) |
| **3. Execute** | Specialists | Spawn in parallel, work autonomously, collaborate peer-to-peer |
| **4. Synthesize** | Designated Synthesizer | Collects all findings, produces final report |

### Why a Planner?

Traditional multi-agent systems require you to define the team structure upfront. Agent Team uses a **planner agent** that:

- Analyzes task complexity and domain requirements
- Identifies which perspectives are needed
- Defines clear boundaries between specialists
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

## Configuration

### Required Settings

```json
// ~/.claude/settings.json
{
  "env": {
    "CLAUDE_CODE_EXPERIMENTAL_AGENT_TEAMS": "1"
  }
}
```

### Optional: Lifecycle Hooks

Claude Code can run hooks as agent teams create and complete work. For example, use `TeammateIdle` as a lightweight quality gate when a teammate is about to stop:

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
