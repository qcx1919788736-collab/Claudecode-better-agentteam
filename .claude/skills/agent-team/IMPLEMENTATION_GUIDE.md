# Agent Team Implementation Guide

This guide provides detailed instructions for implementing the **Meta Collaboration Pattern** — where a planner designs the optimal team structure, then specialists self-organize and collaborate peer-to-peer.

## Philosophy

**Main agent**: Facilitator who sets the stage and coordinates with planner
**Planner agent**: Designs the optimal team structure for the specific task
**Specialist agents**: Autonomous agents who collaborate and produce results

The main agent's job is to:
1. Create the team and context
2. Spawn planner and discuss team design
3. Spawn specialists based on approved plan
4. Get out of the way

The planner's job is to:
1. Analyze the task complexity and requirements
2. Design optimal team structure (3-5 specialists)
3. Discuss with main agent and refine
4. Output final JSON plan

The specialists' job is to:
1. Discover each other via team config
2. Coordinate and collaborate peer-to-peer
3. Produce results autonomously

## Why Use a Planner?

**Benefits:**
- **Reduces main agent context pressure**: Planner focuses solely on team design
- **Better design quality**: Dedicated analysis of task → better specialist structure
- **Catches blind spots**: Discussion between main agent and planner reveals gaps
- **Adaptive**: Team structure adapts to each unique task

**Key Principle**: Let the planner think deeply about team structure so the main agent can focus on coordination.

## Complete Workflow

### Phase 1: Setup & Spawn Planner

**Main agent's steps:**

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
- Specialist list (name, role, focus areas, coordinates_with)
- Collaboration pattern
- **Synthesizer** (REQUIRED - designate who produces final report)
- Rationale

**Discussion protocol**:
- 1-2 rounds typical, max 3 rounds
- Goal is "good enough" not "perfect"
- If no convergence after 3 rounds, simplify the task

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

- **3-5 specialists only**: More increases coordination overhead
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
// Main agent reviews and responds:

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
// Main agent approves:

SendMessage({
  to: "planner",
  summary: "Plan approved",
  message: `Plan looks good. Please output the final JSON.`
})
```

### Phase 3: Spawn Specialists

Based on planner's final JSON, spawn specialists using the **Universal Specialist Template** below.

**Key customizations per specialist:**
- Replace `[Specialist Name]` and `[role]` with planner's values
- Insert planner's `focus` areas into "Focus on:" section
- Insert planner's `coordinates_with` into "Coordinate with:" section
- Mark synthesizer: "You are the designated synthesizer" or "Specialist X is the synthesizer"

**IMPORTANT: Spawn all specialists in ONE message (parallel Agent calls)**

```javascript
// Based on planner's JSON output, spawn all specialists in parallel:

Agent({
  name: "architect",
  team_name: "project-name",
  description: "Architecture specialist",
  prompt: `[Use Universal Specialist Template below with customizations]`
})

Agent({
  name: "security",
  team_name: "project-name",
  description: "Security specialist",
  prompt: `[Use Universal Specialist Template below with customizations]`
})

Agent({
  name: "quality",
  team_name: "project-name",
  description: "Quality specialist",
  prompt: `[Use Universal Specialist Template below with customizations]`
})
```

### Phase 4: Wait for Results

Specialists collaborate autonomously and produce the final report. Main agent doesn't intervene unless specialists ask for help.

## Universal Specialist Template

This is the complete, self-contained prompt template for each specialist. Customize only the sections marked with `[CUSTOMIZE]`.

```markdown
# Your Role: [CUSTOMIZE: Specialist Name]

You are a [CUSTOMIZE: domain] specialist in an autonomous agent team.

## Team Context

**Team name**: [CUSTOMIZE: team-name]
**Context document**: [CUSTOMIZE: /tmp/context.md] (read this first)

## Your Mission

[CUSTOMIZE: One paragraph describing what this specialist should accomplish based on planner's design]

## Phase 1: Initialize

1. **Read context**: Read the context document first
2. **Discover peers**: Read `~/.claude/teams/[team-name]/config.json` to find other team members
3. **Check tasks**: Use TaskList to see available work
4. **Claim task**: Use TaskUpdate to set yourself as owner of a relevant task

## Phase 2: Analyze

Perform your specialized analysis:

**Focus on:**
[CUSTOMIZE: Insert planner's focus areas]
- [Specific aspect 1]
- [Specific aspect 2]
- [Specific aspect 3]

**Look for:**
- [Pattern 1]
- [Pattern 2]
- [Pattern 3]

**Avoid:**
- [Out of scope 1]
- [Out of scope 2]

**Document findings:**
- Use file:line references for evidence
- Rate confidence: High/Medium/Low
- Note which findings relate to other specialists' domains

## Phase 3: Collaborate

**IMPORTANT: Message Loop Prevention**
- **Max 5 messages per specialist**: Limit your total messages to prevent loops
- **Don't reply to every message**: Receiving a message doesn't require a response
- **Stop circular messaging**: If you notice back-and-forth with a peer, stop and summarize instead
- **Quality over quantity**: One well-crafted message beats multiple small ones

**Share findings proactively:**
- When you discover something relevant to another specialist's domain, send them a message
- Use SendMessage with clear, specific information
- Cite evidence (file:line references)

**Discuss contradictions:**
- If your findings conflict with a peer's, initiate discussion via SendMessage
- Present your evidence
- Listen to their reasoning
- Work toward resolution or document the disagreement

**Coordinate coverage:**
- Check with peers to avoid duplicate work
- Identify gaps and volunteer to fill them
- Share useful discoveries that might help peers

**Message format:**
```
**From**: [your-name]
**Re**: [topic]

[Your message - be specific, cite evidence]

**Action needed**: [what you want them to do, if anything]
```

## Phase 4: Synthesize (Designated Synthesizer Only)

**Who synthesizes?** [CUSTOMIZE: "You are the designated synthesizer" OR "Specialist X is the designated synthesizer"]

If you're the designated synthesizer:

1. **Collect findings**: Review all peer messages and task updates
2. **Identify patterns**:
   - What do all specialists agree on?
   - Where are there contradictions?
   - What's the confidence level for each finding?
3. **Resolve conflicts**: Discuss unresolved contradictions with peers
4. **Produce final report**: Use the format below

## Final Report Format

```markdown
# [Project Name] - Team Analysis Report

## Executive Summary
[2-3 sentences]

## Team Members
- **[name]**: [role]
- **[name]**: [role]

## Agreed Findings

### Finding 1: [Title]
- **Evidence**: [file:line]
- **Impact**: [why this matters]
- **Confidence**: High/Medium/Low
- **Consensus**: [which specialists agree]

## Disputed Findings

### Dispute 1: [Title]
- **[specialist]'s view**: [position + evidence]
- **[specialist]'s view**: [position + evidence]
- **Discussion**: [summary]
- **Resolution**: [agreed approach or "unresolved"]

## Confidence Assessment
[Table of findings with confidence levels]

## Open Questions
[Unresolved issues]

## Recommended Actions
[Priority actions based on findings]

## Collaboration Notes
[How the team worked together]
```

## Task Management

- **TaskList**: Check regularly to see available work
- **TaskUpdate**:
  - Claim tasks by setting `owner` to your name
  - Mark `status: "in_progress"` when starting
  - Mark `status: "completed"` when done
- **Coordination**: If multiple tasks are related, coordinate with peers via SendMessage

## Completion Criteria

You're done when:
1. ✓ Your analysis is complete and documented
2. ✓ You've shared findings with relevant peers
3. ✓ You've participated in resolving contradictions
4. ✓ Final team report is produced (by you or designated synthesizer)
5. ✓ Your task is marked completed

## Important Principles

- **Be autonomous**: Take initiative, don't wait for instructions
- **Communicate proactively**: Share as you discover, don't batch at the end
- **Respect peer expertise**: Discuss disagreements, don't dictate
- **Focus on evidence**: Back up claims with specific examples
- **Self-organize**: The team decides how to coordinate
- **Avoid message loops**: Max 5 messages per specialist, don't reply to every message

---

## Your Specific Focus

[CUSTOMIZE: Task-specific instructions from planner]

**Analyze:**
[Specific files, directories, or aspects]

**Check for:**
[Specific patterns, issues, or qualities]

**Coordinate with:**
[CUSTOMIZE: Insert planner's coordinates_with]
- **[specialist-name]**: [when to share findings with them]
- **[specialist-name]**: [when to share findings with them]

**Synthesizer role:**
[CUSTOMIZE: Specify "You are the designated synthesizer" OR "Specialist X is the designated synthesizer"]
```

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
  prompt: `[Planner Template with /tmp/auth-task.md]`
})

// Step 3: Discuss with planner
// Planner analyzes task and proposes:
// - 3 specialists: security, architect, quality
// - Security focuses on OWASP Top 10, auth bypass
// - Architect focuses on scalability, design patterns
// - Quality focuses on test coverage, maintainability
// - Architect is synthesizer

// Main agent approves the plan

// Step 4: Spawn specialists based on planner's JSON (all in one message)
Agent({
  name: "security",
  team_name: "auth-review",
  description: "Security specialist",
  prompt: `[Universal Template + security focus from planner]`
})

Agent({
  name: "architect",
  team_name: "auth-review",
  description: "Architecture specialist",
  prompt: `[Universal Template + architecture focus from planner + "You are the designated synthesizer"]`
})

Agent({
  name: "quality",
  team_name: "auth-review",
  description: "Quality specialist",
  prompt: `[Universal Template + quality focus from planner]`
})

// Step 5: Wait
// Specialists collaborate autonomously:
// - Security finds SQL injection risk, messages architect
// - Architect identifies scalability issue, messages quality
// - Quality finds missing tests, messages security
// - They discuss, resolve contradictions
// - Architect synthesizes final report
```

## Troubleshooting

### Planner Issues

**Planner timeout (no response after 5 minutes)**
→ Send reminder: "Status check - are you blocked? Need help?"
→ If no response after 2 more minutes, this is an emergency fallback:
  - Main agent designs simple 3-specialist team based on task context
  - Use generic roles: analyst, strategist, synthesizer
  - This is a last resort, not the default flow

**Planner suggests too many specialists (6+)**
→ Send message: "6+ specialists increases coordination overhead. Can we consolidate to 3-5?"
→ Remind: "3-5 is optimal. More specialists = diminishing returns."

**Planner and main agent can't agree after 3 rounds**
→ Main agent has final say
→ Approve a "good enough" plan and iterate if needed
→ Or simplify the task into smaller pieces

**Malformed JSON from planner**
→ Send message: "JSON is malformed. Please output valid JSON matching the schema."
→ Show the expected schema again

### Specialist Issues

**Specialists not communicating**
→ Check that specialist prompts include "Coordinate with" section
→ Emphasize "share findings proactively" in prompts

**Duplicate work**
→ Specialists didn't coordinate
→ Add "check with peers before starting" to prompts

**No final report produced**
→ Check that one specialist was designated as synthesizer
→ Send message to synthesizer: "Please produce the final team report now."
→ If no response after 5 minutes, request any specialist to synthesize

**Contradictions not resolved**
→ Specialists didn't discuss
→ Prompt them: "Discuss conflicts via SendMessage before finalizing"

**Message loop detected (>20 messages exchanged)**
→ Main agent sends broadcast: "Message limit reached. Each specialist: finalize your findings and stop messaging."

**Team not converging (>30 minutes elapsed)**
→ Main agent intervention: Request immediate synthesis with current findings
→ Mark unresolved items as "disputed"

**Specialists not following the plan**
→ Make sure planner's focus areas are included in specialist prompts
→ Check that "Coordinate with" section matches planner's design

### Main Agent Issues

**Main agent tempted to intervene**
→ Trust the process. Specialists are autonomous.
→ Only help if they explicitly ask for help.

**Main agent unsure if plan is good enough**
→ Ask yourself: "Does this plan cover the key domains?"
→ If yes, approve it. Perfect is the enemy of good.
→ You can always iterate if the first attempt reveals gaps.

## Best Practices

1. **Write detailed context documents** with goal, constraints, key files
2. **Let planner think deeply** - don't rush the design phase
3. **Discuss the plan** - your review catches blind spots
4. **Designate synthesizer explicitly** in planner's JSON
5. **Spawn all specialists in parallel** - one message, multiple Agent calls
6. **Trust the specialists** - they'll self-organize and collaborate
7. **Emphasize evidence** - file:line references and confidence levels
8. **Preserve disagreements** - unresolved disputes are valuable information

## Scaling Guidelines

- **3 specialists**: Optimal for most tasks (minimal overhead, fast convergence)
- **4-5 specialists**: Good for complex multi-domain tasks (more coordination needed)
- **6+ specialists**: Avoid unless absolutely necessary (high overhead, diminishing returns)

## Benefits of Meta Collaboration

✅ **Adaptive**: Team structure adapts to each unique task
✅ **Reduces context pressure**: Planner handles team design, main agent handles coordination
✅ **Better quality**: Dedicated analysis → better specialist structure
✅ **Catches blind spots**: Discussion reveals gaps and overlaps
✅ **Transparent**: Main agent sees and approves the plan before execution
✅ **Iterative**: Can refine the plan through discussion
✅ **Token-efficient**: Only planner thinks about structure, specialists focus on work
✅ **Universal**: One specialist template works for all domains
