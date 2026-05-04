# Example: Design Review

Use agent-team for architecture/design review.

## Prompt

```
/agent-team Review the proposed microservices migration plan in docs/migration-plan.md
```

## What Happens

1. **Planner** proposes:
   - `feasibility-specialist` — technical risks, dependencies, timeline
   - `data-specialist` — data consistency, migration strategy, rollback
   - `ops-specialist` — deployment, monitoring, incident response (synthesizer)

2. **Specialists** review the plan from different angles:
   - Feasibility flags underestimated service coupling
   - Data identifies missing migration rollback strategy
   - Ops notes insufficient observability between services

3. **Synthesizer** produces risk-adjusted migration recommendation

## Output Structure

```markdown
# Microservices Migration - Design Review Report

## Executive Summary
Plan is viable with modifications. Key risks: data migration, service coupling.

## Risk Assessment
### Critical Risks
1. No rollback strategy for data migration
2. Underestimated inter-service dependencies

### Mitigations
1. Implement shadow writes during migration period
2. Map all service dependencies before splitting

## Go/No-Go Recommendation
Conditional Go — address critical risks before Phase 1.
```
