# Product and Sprint Burndowns

Story points remaining per day (Central time) for the
[Code Coach project tracker](https://github.com/users/ianebeckett/projects/3).
Each chart compares the points still to do (blue) with an ideal line (grey)
that falls evenly from the starting scope to zero on the last day. When scope
is added, the remaining line jumps up; when an item is done or cancelled, it
drops. Mermaid charts have no legend, so the line colors are explained under
each chart.

## How the numbers are counted

- **Points:** the tracker's *Story points* field.
- **Remaining:** total scope minus points done on that day.
- **Done:** the day the pull request that delivered the item merged into
  `main`. Where an issue was closed later than its merge, the merge date is used,
  because that is when the Increment existed. An item with no merged code is not
  done, even if its issue is closed.
- **Cancelled:** an issue closed as *not planned* leaves scope on its close date
  and is not counted as done.
- **Carried over:** an item unfinished at a Sprint Review leaves that sprint's
  scope and joins the next sprint's scope, as the Scrum Guide describes.
- **Scope added:** the day the item was added to the backlog. #115 consolidates
  the README tasks #108 and #109 from the November 23 Sprint 3 plan, so it is
  counted from November 23.

| Sprint | Dates | Points planned | Done in sprint | Cancelled | Carried over |
|---|---|---:|---:|---:|---:|
| Sprint 1 | Oct 20 – Nov 2 | 10 | 10 | 0 | 0 |
| Sprint 2 | Nov 3 – Nov 23 | 7 | 4 | 2 | 1 (US5, to Sprint 3) |
| Sprint 3 | Nov 23 – Dec 7 | 8 (7 + US5) | 8 | 0 | 0 |

Sprint 2 ends with its Review on the morning of November 23. Sprint 3 starts
with Planning that afternoon.

---

## Product burndown

```mermaid
%%{init: {"xyChart": {"width": 1400, "height": 450}, "themeVariables": {"xyChart": {"plotColorPalette": "#2563eb, #9ca3af"}}}}%%
xychart-beta
    title "Product burndown — story points remaining"
    x-axis ["10/20","10/21","10/22","10/23","10/24","10/25","10/26","10/27","10/28","10/29","10/30","10/31","11/01","11/02","11/03","11/04","11/05","11/06","11/07","11/08","11/09","11/10","11/11","11/12","11/13","11/14","11/15","11/16","11/17","11/18","11/19","11/20","11/21","11/22","11/23","11/24","11/25","11/26","11/27","11/28","11/29","11/30","12/01","12/02","12/03","12/04","12/05","12/06","12/07"]
    y-axis "Story points remaining" 0 --> 14
    line [14,13,13,12,10,10,10,10,4,4,4,4,4,4,4,7,7,7,7,7,4,3,2,2,2,2,2,2,2,2,2,2,2,2,8,8,8,8,7,6,6,5,5,5,3,2,2,0,0]
    line [14,13.7,13.4,13.1,12.8,12.5,12.2,12,11.7,11.4,11.1,10.8,10.5,10.2,9.9,9.6,9.3,9,8.8,8.5,8.2,7.9,7.6,7.3,7,6.7,6.4,6.1,5.8,5.5,5.2,5,4.7,4.4,4.1,3.8,3.5,3.2,2.9,2.6,2.3,2,1.8,1.5,1.2,0.9,0.6,0.3,0]
```

**Blue** = points remaining · **Grey** = ideal burndown from the starting scope

The remaining line rises on November 4 and November 23, when the Sprint 2 and
Sprint 3 items joined the backlog, and reaches zero on December 6.

| Date | Event | Scope | Done | Remaining |
|---|---|---:|---:|---:|
| Oct 20 | Product Backlog created: 10 user stories | 14 | 0 | 14 |
| Oct 21 | US7 Online Judge (#4) | 14 | 1 | 13 |
| Oct 23 | US1 Roadmap (#42) | 14 | 2 | 12 |
| Oct 24 | US3 AI Code Review (#40, #45) | 14 | 4 | 10 |
| Oct 28 | US4 Socratic Auditing (#47), US6 History (#54), US2 Spaced Repetition (#55) | 14 | 10 | 4 |
| Nov 4 | Sprint 2 items added: #77, #79, #80 | 17 | 10 | 7 |
| Nov 9 | #77 My account page (#86), #79 Deploy to production; US9 cancelled | 16 | 12 | 4 |
| Nov 10 | US8 Turn-based Interview (#85) | 16 | 13 | 3 |
| Nov 11 | #80 Language selection (#87) | 16 | 14 | 2 |
| Nov 23 | Sprint 3 items added (#103–#107, #115); US10 cancelled | 22 | 14 | 8 |
| Nov 27 | US5 Post-Session Feedback (#102) | 22 | 15 | 7 |
| Nov 28 | #115 README and documentation | 22 | 16 | 6 |
| Nov 30 | #105 Syntax highlighting (#116) | 22 | 17 | 5 |
| Dec 3 | #103 Indentation (#124), #107 C++ compiler errors (#121) | 22 | 19 | 3 |
| Dec 4 | #104 Architecture diagrams (#114) | 22 | 20 | 2 |
| Dec 6 | #106 Code formatting (#127) | 22 | 22 | **0** |

---

## Sprint 1 burndown (Oct 20 – Nov 2)

```mermaid
%%{init: {"xyChart": {"width": 900, "height": 400}, "themeVariables": {"xyChart": {"plotColorPalette": "#2563eb, #9ca3af"}}}}%%
xychart-beta
    title "Sprint 1 burndown — story points remaining"
    x-axis ["10/20","10/21","10/22","10/23","10/24","10/25","10/26","10/27","10/28","10/29","10/30","10/31","11/01","11/02"]
    y-axis "Story points remaining" 0 --> 10
    line [10,9,9,8,6,6,6,6,0,0,0,0,0,0]
    line [10,9.2,8.5,7.7,6.9,6.2,5.4,4.6,3.8,3.1,2.3,1.5,0.8,0]
```

**Blue** = points remaining · **Grey** = ideal burndown

Planned: US7 (1), US1 (1), US3 (2), US4 (2), US2 (1), US6 (3) = 10 pts.
All 10 points were done by October 28, five days before the sprint ended.

| Date | Completed | Remaining |
|---|---|---:|
| Oct 20 | Sprint start | 10 |
| Oct 21 | US7 Online Judge (#4) | 9 |
| Oct 23 | US1 Roadmap (#42) | 8 |
| Oct 24 | US3 AI Code Review (#40, #45) | 6 |
| Oct 28 | US4 Socratic Auditing (#47), US6 History (#54), US2 Spaced Repetition (#55) | 0 |

---

## Sprint 2 burndown (Nov 3 – Nov 23)

```mermaid
%%{init: {"xyChart": {"width": 1100, "height": 400}, "themeVariables": {"xyChart": {"plotColorPalette": "#2563eb, #9ca3af"}}}}%%
xychart-beta
    title "Sprint 2 burndown — story points remaining"
    x-axis ["11/03","11/04","11/05","11/06","11/07","11/08","11/09","11/10","11/11","11/12","11/13","11/14","11/15","11/16","11/17","11/18","11/19","11/20","11/21","11/22","11/23"]
    y-axis "Story points remaining" 0 --> 7
    line [7,7,7,7,7,7,4,3,2,2,2,2,2,2,2,2,2,2,2,2,0]
    line [7,6.6,6.3,6,5.6,5.2,4.9,4.5,4.2,3.9,3.5,3.1,2.8,2.4,2.1,1.8,1.4,1.1,0.7,0.4,0]
```

**Blue** = points remaining · **Grey** = ideal burndown

Planned: #79 (1), #80 (1), #77 (1), US5 (1), US8 (1), US9 (1), US10 (1) = 7 pts.
Remaining drops when a story is done, cancelled, or carried over to the next
sprint.

| Date | Change | Scope | Remaining |
|---|---|---:|---:|
| Nov 3 | Sprint start | 7 | 7 |
| Nov 9 | #79 Deploy to production and #77 My account page done; US9 Voice Explanation cancelled | 6 | 4 |
| Nov 10 | US8 Turn-based Interview done (#85) | 6 | 3 |
| Nov 11 | #80 Language selection done (#87) | 6 | 2 |
| Nov 23 | At the Sprint Review: US10 Interview Scoring cancelled; US5 Post-Session Feedback carried over to Sprint 3 | 4 | 0 |

US5 Post-Session Feedback (1 pt) was not finished by the Review, so it moved
to Sprint 3 and merged there on November 27 (#102).

---

## Sprint 3 burndown (Nov 23 – Dec 7)

```mermaid
%%{init: {"xyChart": {"width": 900, "height": 400}, "themeVariables": {"xyChart": {"plotColorPalette": "#2563eb, #9ca3af"}}}}%%
xychart-beta
    title "Sprint 3 burndown — story points remaining"
    x-axis ["11/23","11/24","11/25","11/26","11/27","11/28","11/29","11/30","12/01","12/02","12/03","12/04","12/05","12/06","12/07"]
    y-axis "Story points remaining" 0 --> 8
    line [8,8,8,8,7,6,6,5,5,5,3,2,2,0,0]
    line [8,7.4,6.9,6.3,5.7,5.1,4.6,4,3.4,2.9,2.3,1.7,1.1,0.6,0]
```

**Blue** = points remaining · **Grey** = ideal burndown

Planned: #103 (1), #104 (1), #105 (1), #106 (2), #107 (1), #115 (1) = 7 pts,
plus US5 (1) carried over from Sprint 2 = 8 pts.

| Date | Completed | Remaining |
|---|---|---:|
| Nov 23 | Sprint start, with US5 carried over | 8 |
| Nov 27 | US5 Post-Session Feedback (#102) | 7 |
| Nov 28 | #115 README and documentation | 6 |
| Nov 30 | #105 Syntax highlighting (#116) | 5 |
| Dec 3 | #103 Indentation (#124), #107 C++ compiler errors (#121) | 3 |
| Dec 4 | #104 Architecture diagrams (#114) | 2 |
| Dec 6 | #106 Code formatting (#127) | 0 |

---

*Sources: merge history of `main`, issue state reasons and close dates, and
tracker story points, as of December 6, 2026.*
