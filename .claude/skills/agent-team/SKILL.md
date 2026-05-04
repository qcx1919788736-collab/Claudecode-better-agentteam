---
name: agent-team
description: Spawn autonomous agent teams with adaptive structure - a planner designs the optimal team, then specialists collaborate peer-to-peer to complete complex tasks.
when_to_use: When you need multiple agents to collaborate on complex tasks (review, analysis, research) with autonomous coordination and peer communication
user-invocable: true
allowed-tools: [TeamCreate, TaskCreate, TaskList, TaskUpdate, Agent, SendMessage, Read, Write]
context: inline
version: 5.0.0
---

# Agent Team Collaboration Skill

Spawn autonomous agent teams where a **planner designs the optimal structure**, then specialists collaborate peer-to-peer to complete the task.

## Architecture: Meta Collaboration

```
User Task
  ↓
Main Agent (You)
  ├─> Create team + context document
  ├─> Spawn Planner agent
  ├─> Discuss with Planner (multi-turn)
  ├─> Planner designs optimal team structure
  ├─> Spawn specialists based on plan
  └─> Wait for results

Planner Agent:
  ├─> Analyze task complexity
  ├─> Design team structure (3-5 specialists)
  ├─> Define collaboration pattern
  └─> Output JSON plan

Specialist Agents (Autonomous):
  ├─> Discover peers via team config
  ├─> Communicate via SendMessage (peer-to-peer)
  ├─> Coordinate work and share findings
  ├─> Self-organize to complete tasks
  └─> Produce final team report
```

**Key Principle**: Let the planner design the optimal team structure for each unique task.

## Core Constraint

**Sub-agents do NOT have the Agent tool.** Only the main agent can spawn agents. But once spawned, specialists have full autonomy to communicate and coordinate.

## Protocol: 4-Phase Meta Collaboration

### Phase 1: Setup & Spawn Planner

**Your job as main agent:**

```javascript
// 1. Create team
TeamCreate({
  team_name: "project-name",
  description: "Brief description of the task"
})

// 2. Write context document with user's task
Write({
  file_path: "/tmp/task-context.md",
  content: `# User Task

${user_task_description}

## Project Path
/absolute/path/to/project

## Additional Context
- [Key information 1]
- [Key information 2]
- [Known constraints]

## Success Criteria
- [What good looks like]
`
})

// 3. Spawn planner
Agent({
  name: "planner",
  team_name: "project-name",
  description: "Team planner",
  prompt: `# Your Role: Team Planner

Design an optimal agent team structure for the user's task.

## Setup

**Team name**: project-name
**Task context**: /tmp/task-context.md (read this first)

## Process

### 1. Analyze Task
Read the context document and determine:
- What domains/perspectives are needed?
- How many specialists? (3-5 optimal, max 5)
- Dependencies between domains?

### 2. Design Team & Discuss
Send your plan to team-lead via SendMessage. Include:
- Specialist list (name, role, focus areas, coordinates with)
- Collaboration pattern
- **Synthesizer** (REQUIRED - designate who produces final report)
- Rationale

**Discussion protocol**: 1-2 rounds typical, max 3. Approve when "good enough" not "perfect". If no convergence after 3 rounds, simplify the task.

### 3. Output Final JSON
Once approved, output this exact format:

\`\`\`json
{
  "specialists": [
    {
      "name": "specialist-a",
      "role": "Domain A analysis",
      "focus": ["aspect 1", "aspect 2"],
      "coordinates_with": ["specialist-b"],
      "tools": ["Read", "Bash"]
    }
  ],
  "collaboration_pattern": "Share findings proactively, discuss contradictions",
  "synthesizer": "specialist-a",
  "success_criteria": ["criterion 1", "criterion 2"]
}
\`\`\`

## Key Constraints

- **3-5 specialists only**: More increases overhead
- **Synthesizer is mandatory**: Must be designated in JSON
- **Clear boundaries**: Each specialist needs distinct focus
- **Evidence-based**: Base recommendations on task analysis

## Completion

Done when: (1) Plan discussed with team-lead, (2) Plan approved, (3) JSON output
`
})
```

### Phase 2: Discuss with Planner

Use SendMessage to discuss the plan with planner.

**Discussion Protocol:**
- **1-2 rounds typical**: Most plans converge quickly
- **Max 3 rounds**: If no convergence after 3 rounds, simplify the task
- **Approval criteria**: "Good enough" not "perfect"
- **When to abort**: No agreement after 3 rounds → break task into simpler pieces

**Discussion flow:**
- Ask clarifying questions
- Suggest adjustments
- Request alternatives
- Approve when plan is workable

**Example discussion:**

```javascript
// Round 1: Planner sends initial plan
// You review and respond:

SendMessage({
  to: "planner",
  summary: "Plan feedback",
  message: `Good start. A few questions:

1. Do we need both "architect" and "design" specialists? Seems like overlap.
2. Should we add a "performance" specialist given the scale requirements?
3. Who should be the synthesizer?

Please revise the plan.`
})

// Round 2: Planner revises and sends updated plan
// You approve (good enough):

SendMessage({
  to: "planner",
  summary: "Plan approved",
  message: `Plan looks good. Please output the final JSON.`
})
```

### Phase 3: Spawn Specialists

Based on planner's final JSON, spawn specialists using the **Universal Specialist Template** from IMPLEMENTATION_GUIDE.md.

**Template location**: See IMPLEMENTATION_GUIDE.md lines 73-251 for the complete specialist prompt template.

**Key customizations per specialist:**
- Replace `[Specialist Name]` and `[role]` with planner's values
- Insert planner's `focus` areas into "Focus on:" section
- Insert planner's `coordinates_with` into "Coordinate with:" section
- Mark synthesizer: "You are the designated synthesizer" or "Specialist X is the synthesizer"

**Example spawn:**

```javascript
// Based on planner's JSON output
Agent({
  name: "architect",
  team_name: "project-name",
  description: "Architecture specialist",
  prompt: `[Use Universal Specialist Template from IMPLEMENTATION_GUIDE.md]

  # Your Role: Architect
  [... full template with customizations ...]

  **Focus on:**
  - Scalability considerations
  - Design patterns used (or missing)
  - Module structure and organization

  **Coordinate with:**
  - **security**: Share architectural decisions that impact security
  - **quality**: Share structural issues that impact maintainability

  **Synthesizer role**: You are the designated synthesizer.
  `
})

// Spawn remaining specialists with same template pattern
```

### Phase 4: Wait for Results

Specialists collaborate autonomously and produce the final report. You don't intervene unless they ask for help.

## Universal Specialist Template (Reference)

**The canonical specialist template is in IMPLEMENTATION_GUIDE.md (lines 73-251).**

When spawning specialists, use that template and customize only the "Your Mission" section with:
- **Focus on**: Planner's focus areas
- **Coordinate with**: Planner's coordination guidance
- **Synthesizer role**: Whether this specialist is the synthesizer

Do not duplicate the full template here. See IMPLEMENTATION_GUIDE.md for the complete, up-to-date template.

## Complete Example: Auth Module Review

```javascript
// User: "Review the authentication module for production readiness"

// Step 1: Setup
TeamCreate({
  team_name: "auth-review",
  description: "Auth module production readiness review"
})

Write({
  file_path: "/tmp/auth-task.md",
  content: `# Task: Auth Module Production Readiness Review

## Goal
Comprehensive review before production deployment

## Project
Path: /home/user/project/src/auth/

## Context
- Critical security component
- Must maintain backward compatibility
- Performance is secondary to security
- Known issue: inconsistent session timeout handling

## Success Criteria
- All security vulnerabilities identified
- Architecture scalability assessed
- Code quality gaps documented
- Clear go/no-go recommendation
`
})

// Step 2: Spawn planner
Agent({
  name: "planner",
  team_name: "auth-review",
  description: "Team planner",
  prompt: `[Planner Template with task-context.md]`
})

// Step 3: Discuss with planner
// Planner analyzes task and proposes:
// - 3 specialists: security, architect, quality
// - Security focuses on OWASP Top 10, auth bypass
// - Architect focuses on scalability, design patterns
// - Quality focuses on test coverage, maintainability
// - Architect is synthesizer

// You approve the plan

// Step 4: Spawn specialists based on plan
Agent({ name: "security", prompt: `[Universal Template + security focus]` })
Agent({ name: "architect", prompt: `[Universal Template + architecture focus]` })
Agent({ name: "quality", prompt: `[Universal Template + quality focus]` })

// Step 5: Wait
// Specialists collaborate autonomously:
// - Security finds SQL injection risk, messages architect
// - Architect identifies scalability issue, messages quality
// - Quality finds missing tests, messages security
// - They discuss, resolve contradictions
// - Architect synthesizes final report
```

## Benefits of Meta Collaboration

✅ **Adaptive**: Team structure adapts to each unique task
✅ **Optimized**: Planner considers task-specific needs
✅ **Transparent**: You see and approve the plan before execution
✅ **Iterative**: You can refine the plan through discussion
✅ **Token-efficient**: Only planner thinks about structure
✅ **Universal**: One specialist template works for all domains

## Troubleshooting

**Planner suggests too many specialists**
→ Ask planner to consolidate. Remind them 3-5 is optimal.

**Specialists not following the plan**
→ Make sure plan details are included in specialist prompts.

**Planner and main agent can't agree**
→ Main agent has final say. Approve a "good enough" plan and iterate if needed.

**Specialists not communicating**
→ Check that specialist prompts emphasize collaboration and include "Coordinates with" section.

**No final report produced**
→ Make sure one specialist is designated as synthesizer in their prompt.

## Failure Recovery

**Planner timeout (no response after 5 minutes)**
→ Main agent designs a simple 3-specialist team directly, skip planner discussion.

**Malformed JSON from planner**
→ Send message to planner: "JSON is malformed. Please output valid JSON matching the schema."

**Specialist stuck (no progress after 10 minutes)**
→ Send message to specialist: "Status check - are you blocked? Need help?"
→ If no response, consider the specialist's work incomplete and proceed with other specialists.

**No synthesizer produces report**
→ Main agent sends message to designated synthesizer: "Please produce the final team report now."
→ If still no report after 5 minutes, main agent can request any specialist to synthesize.

**Message loop detected (>20 messages exchanged)**
→ Main agent sends broadcast: "Message limit reached. Each specialist: finalize your findings and stop messaging."

**Team not converging (>30 minutes elapsed)**
→ Main agent intervention: Request immediate synthesis with current findings, mark unresolved items as "disputed."

## Scaling Guidelines

- **3 specialists**: Optimal for most tasks (minimal overhead)
- **4-5 specialists**: Good for complex multi-domain tasks
- **6+ specialists**: Avoid unless absolutely necessary (high coordination overhead)

## When to Use This Skill

**Use agent-team when:**
- Task is complex and multi-faceted
- Multiple perspectives improve quality
- Peer review and debate add value
- You're not sure what specialists are needed

**Don't use when:**
- Task is simple or single-domain
- You need fast answers (coordination adds latency)
- Task is strictly sequential with hard dependencies
