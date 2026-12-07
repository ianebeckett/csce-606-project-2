# Product and Sprint Burnups

Story points per day (Central time) for the
[Code Coach project tracker](https://github.com/users/ianebeckett/projects/3).
Each chart shows cumulative points completed against total scope; the gap
between the lines is the work remaining. Mermaid charts have no legend, so the
line colors are explained under each chart.

## How the numbers are counted

- **Points:** the tracker's *Story points* field.
- **Done:** the day the pull request that delivered the item merged into
  `main`. Where an issue was closed later than its merge, the merge date is used,
  because that is when the Increment existed. An item with no merged code is not
  done, even if its issue is closed.
- **Cancelled:** an issue closed as *not planned* leaves scope on its close date
  and is not counted as done.
- **Scope added:** the day the item was added to the backlog. #115 consolidates
  the README tasks #108 and #109 from the November 23 Sprint 3 plan, so it is
  counted from November 23.

| Sprint | Dates | Points planned | Done in sprint | Cancelled | Not done at sprint end |
|---|---|---:|---:|---:|---:|
| Sprint 1 | Oct 20 – Nov 2 | 10 | 10 | 0 | 0 |
| Sprint 2 | Nov 3 – Nov 23 | 7 | 4 | 2 | 1 (US5, carried over) |
| Sprint 3 | Nov 23 – Dec 7 | 7 | 7 | 0 | 0 |

Sprint 2 ends with its Review on the morning of November 23. Sprint 3 starts
with Planning that afternoon.

---

## Product burnup

```mermaid
%%{init: {"xyChart": {"width": 1400, "height": 450}, "themeVariables": {"xyChart": {"plotColorPalette": "#2563eb, #9ca3af"}}}}%%
xychart-beta
    title "Product burnup — story points"
    x-axis ["10/20","10/21","10/22","10/23","10/24","10/25","10/26","10/27","10/28","10/29","10/30","10/31","11/01","11/02","11/03","11/04","11/05","11/06","11/07","11/08","11/09","11/10","11/11","11/12","11/13","11/14","11/15","11/16","11/17","11/18","11/19","11/20","11/21","11/22","11/23","11/24","11/25","11/26","11/27","11/28","11/29","11/30","12/01","12/02","12/03","12/04","12/05","12/06","12/07"]
    y-axis "Story points" 0 --> 24
    line [0,1,1,2,4,4,4,4,10,10,10,10,10,10,10,10,10,10,10,10,12,13,14,14,14,14,14,14,14,14,14,14,14,14,14,14,14,14,15,16,16,17,17,17,19,20,20,22,22]
    line [14,14,14,14,14,14,14,14,14,14,14,14,14,14,14,17,17,17,17,17,16,16,16,16,16,16,16,16,16,16,16,16,16,16,22,22,22,22,22,22,22,22,22,22,22,22,22,22,22]
```

**Blue** = points completed (cumulative) · **Grey** = total scope

| Date | Event | Scope | Done |
|---|---|---:|---:|
| Oct 20 | Product Backlog created: 10 user stories | 14 | 0 |
| Oct 21 | US7 Online Judge (#4) | 14 | 1 |
| Oct 23 | US1 Roadmap (#42) | 14 | 2 |
| Oct 24 | US3 AI Code Review (#40, #45) | 14 | 4 |
| Oct 28 | US4 Socratic Auditing (#47), US6 History (#54), US2 Spaced Repetition (#55) | 14 | 10 |
| Nov 4 | Sprint 2 items added: #77, #79, #80 | 17 | 10 |
| Nov 9 | #77 My account page (#86), #79 Deploy to production; US9 cancelled | 16 | 12 |
| Nov 10 | US8 Turn-based Interview (#85) | 16 | 13 |
| Nov 11 | #80 Language selection (#87) | 16 | 14 |
| Nov 23 | Sprint 3 items added (#103–#107, #115); US10 cancelled | 22 | 14 |
| Nov 27 | US5 Post-Session Feedback (#102) | 22 | 15 |
| Nov 28 | #115 README and documentation | 22 | 16 |
| Nov 30 | #105 Syntax highlighting (#116) | 22 | 17 |
| Dec 3 | #103 Indentation (#124), #107 C++ compiler errors (#121) | 22 | 19 |
| Dec 4 | #104 Architecture diagrams (#114) | 22 | 20 |
| Dec 6 | #106 Code formatting (#127) | 22 | **22** |

---

## Sprint 1 burnup (Oct 20 – Nov 2)

```mermaid
%{init: {"xyChart": {"width": 900, "height": 400}, "themeVariables": {"xyChart": {"plotColorPalette": "#2563eb, #9ca3af"}}}}%
xychart-beta
    title "Sprint 1 burnup — story points"
    x-axis ["10/20","10/21","10/22","10/23","10/24","10/25","10/26","10/27","10/28","10/29","10/30","10/31","11/01","11/02"]
    y-axis "Story points" 0 --> 10
    line [0,1,1,2,4,4,4,4,10,10,10,10,10,10]
    line [10,10,10,10,10,10,10,10,10,10,10,10,10,10]
```

**Blue** = points completed (cumulative) · **Grey** = sprint scope

Planned: US7 (1), US1 (1), US3 (2), US4 (2), US2 (1), US6 (3) = 10 pts.
All 10 points were done by October 28, five days before the sprint ended.

| Date | Completed | Done |
|---|---|---:|
| Oct 21 | US7 Online Judge (#4) | 1 |
| Oct 23 | US1 Roadmap (#42) | 2 |
| Oct 24 | US3 AI Code Review (#40, #45) | 4 |
| Oct 28 | US4 Socratic Auditing (#47), US6 History (#54), US2 Spaced Repetition (#55) | 10 |

---

## Sprint 2 burnup (Nov 3 – Nov 23)

```mermaid
%{init: {"xyChart": {"width": 1100, "height": 400}, "themeVariables": {"xyChart": {"plotColorPalette": "#2563eb, #9ca3af"}}}}%
xychart-beta
    title "Sprint 2 burnup — story points"
    x-axis ["11/03","11/04","11/05","11/06","11/07","11/08","11/09","11/10","11/11","11/12","11/13","11/14","11/15","11/16","11/17","11/18","11/19","11/20","11/21","11/22","11/23"]
    y-axis "Story points" 0 --> 7
    line [0,0,0,0,0,0,2,3,4,4,4,4,4,4,4,4,4,4,4,4,4]
    line [7,7,7,7,7,7,6,6,6,6,6,6,6,6,6,6,6,6,6,6,5]
```

**Blue** = points completed (cumulative) · **Grey** = sprint scope

Planned: #79 (1), #80 (1), #77 (1), US5 (1), US8 (1), US9 (1), US10 (1) = 7 pts.
Scope falls by one point each time a story is cancelled.

| Date | Change | Done | Scope |
|---|---|---:|---:|
| Nov 9 | #79 Deploy to production and #77 My account page done; US9 Voice Explanation cancelled | 2 | 6 |
| Nov 10 | US8 Turn-based Interview done (#85) | 3 | 6 |
| Nov 11 | #80 Language selection done (#87) | 4 | 6 |
| Nov 23 | US10 Interview Scoring cancelled at the Sprint Review | 4 | 5 |

US5 Post-Session Feedback (1 pt) was carried over and merged on November 27
(#102).

---

## Sprint 3 burnup (Nov 23 – Dec 7)

```mermaid
%{init: {"xyChart": {"width": 900, "height": 400}, "themeVariables": {"xyChart": {"plotColorPalette": "#2563eb, #9ca3af"}}}}%
xychart-beta
    title "Sprint 3 burnup — story points"
    x-axis ["11/23","11/24","11/25","11/26","11/27","11/28","11/29","11/30","12/01","12/02","12/03","12/04","12/05","12/06","12/07"]
    y-axis "Story points" 0 --> 7
    line [0,0,0,0,0,1,1,2,2,2,4,5,5,7,7]
    line [7,7,7,7,7,7,7,7,7,7,7,7,7,7,7]
```

**Blue** = points completed (cumulative) · **Grey** = sprint scope

Planned: #103 (1), #104 (1), #105 (1), #106 (2), #107 (1), #115 (1) = 7 pts.

| Date | Completed | Done |
|---|---|---:|
| Nov 28 | #115 README and documentation | 1 |
| Nov 30 | #105 Syntax highlighting (#116) | 2 |
| Dec 3 | #103 Indentation (#124), #107 C++ compiler errors (#121) | 4 |
| Dec 4 | #104 Architecture diagrams (#114) | 5 |
| Dec 6 | #106 Code formatting (#127) | 7 |

---

*Sources: merge history of `main`, issue state reasons and close dates, and
tracker story points, as of December 6, 2026.*
