# Example: Code Review

Trigger agent-team for a comprehensive code review.

## Prompt

```
/agent-team Review the src/payment/ module for production readiness
```

## What Happens

1. **Planner** analyzes the payment module and proposes:
   - `security` specialist — PCI compliance, injection attacks, data leakage
   - `architect` — scalability, error handling, circuit breakers (synthesizer)
   - `quality` — test coverage, logging, code maintainability

2. **Specialists** work autonomously:
   - Security finds unmasked card numbers in logs
   - Architect identifies missing retry logic for gateway calls
   - Quality discovers 40% test coverage on critical paths
   - They cross-reference findings and resolve contradictions

3. **Synthesizer** produces final report with:
   - 3 agreed findings (High confidence)
   - 1 disputed finding (resolved after discussion)
   - Priority action items

## Output Structure

```markdown
# Payment Module - Team Analysis Report

## Executive Summary
...

## Agreed Findings
### Finding 1: Unmasked card numbers in application logs
- Evidence: src/payment/logger.ts:45
- Impact: PCI DSS violation
- Confidence: High
- Consensus: security, architect, quality

## Disputed Findings
### Dispute 1: Missing circuit breaker for payment gateway
- architect's view: Circuit breaker needed for resilience
- quality's view: Existing retry logic is sufficient
- Resolution: Add circuit breaker with fallback to retry

## Recommended Actions
1. [P0] Mask card numbers in logs immediately
2. [P1] Add circuit breaker for gateway integration
3. [P1] Increase test coverage on payment flows
```
