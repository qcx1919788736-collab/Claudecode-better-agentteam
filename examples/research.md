# Example: Research Task

Use agent-team for multi-perspective research.

## Prompt

```
/agent-team Research the best state management solution for our React app
```

## What Happens

1. **Planner** proposes:
   - `dx-specialist` — developer experience, learning curve, community
   - `performance-specialist` — bundle size, render performance, memory
   - `architecture-specialist` — scalability, testability, patterns (synthesizer)

2. **Specialists** research independently, then share findings:
   - DX finds Zustand has lowest learning curve, Redux Toolkit best docs
   - Performance benchmarks show Jotai best for granular updates
   - Architecture notes Redux Toolkit best for large teams

3. **Synthesizer** produces comparison matrix with trade-offs

## Output Structure

```markdown
# State Management - Team Research Report

## Executive Summary
Recommend Redux Toolkit for team scalability, Zustand for rapid prototyping.

## Comparison Matrix
| Criteria | Redux Toolkit | Zustand | Jotai | Recoil |
|----------|--------------|---------|-------|--------|
| DX       | Good         | Best    | Good  | Fair   |
| Perf    | Good         | Good    | Best  | Fair   |
| Scale   | Best         | Fair    | Fair  | Good   |

## Recommended Actions
1. Adopt Redux Toolkit for the main app
2. Consider Zustand for internal tools
3. Prototype with Jotai for performance-critical features
```
