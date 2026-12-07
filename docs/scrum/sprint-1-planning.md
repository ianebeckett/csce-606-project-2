# Sprint 1 Planning

**Sprint dates:** October 20–November 2, 2026, ending with the Sprint Review,
Retrospective, and mid-project deliverables. See the [burndown charts](burndown.md).

## Sprint Goal

Deliver a usable first version of Code Coach: a learner can find a problem
on the roadmap, submit Ruby code to the online judge and see the result, get
AI code review and Socratic coaching, and track progress through spaced
repetition and learning history. This covers the six Round 1 user stories
(US1–US4, US6, US7) below.

This goal was written down after the Sprint, from the stories the team
selected at Planning; confirm the wording with the team.

## Round 1 — Parallel Development (All 6 Members)

Story points match the [project tracker](https://github.com/users/ianebeckett/projects/3),
where the team re-estimated every item on one shared scale; the
[burndown charts](burndown.md) use the same values.

| Person | User Story | Story Points |
|---|---|---|
| A | US1 — Roadmap & Problem Discovery | 1 |
| B | US2 — Spaced Repetition | 1 |
| C | US3 — AI Code Review | 2 |
| D | US4 — Socratic Conceptual Auditing | 2 |
| E | US6 — Learning History & Analytics | 3 |
| F | **US7 — Online Judge & Error Recovery** | 1 |

All six members can start in parallel, using mock data where dependencies are not yet implemented. US7 is the highest priority.

## Round 2 — Remaining User Stories

| Person | User Story | Story Points |
|---|---|---|
| B | US5 — Post-Session Feedback | 1 |

B starts US5 after completing US2. Integration requires US4.

## Integration Order (Topological Sort)

| Wave | User Stories | Dependencies |
|---|---|---|
| 1 | US1, US4, US7 | None |
| 2 | US2, US3, US5 | US7 for US2/US3; US4 for US5 |
| 3 | US6 | US2, US3, US4, US7 |

**Total: 7 MVP User Stories, 48 Story Points, 6 Members (8 points each).**

Development can overlap across waves using mocks, but final integration should respect these dependencies.
