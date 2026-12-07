# Code Coach

Code Coach helps students prepare for coding interviews. It combines a
prerequisite-based roadmap, an online judge for Ruby, Python, Go, and C++,
spaced-repetition reviews, and Premium AI coaching, code review, and mock
interviews.

- **Live app:** <https://codecoach-368f4d281974.herokuapp.com/>
- **Project tracker:** [GitHub Project](https://github.com/users/ianebeckett/projects/3)
- **Team:** Ian Beckett (`ianebeckett`), Han-Ju Chen (`Future-Outlier`),
  Eugene Ku (`Eugene29`), Michael Zhou (`Mick1011`), Chibuzo Ufomba
  (`cufomba-tamu`), Salvador Pruneda (`Spruneda134`)

## Getting started

### Use the deployed app

1. Open the [live app](https://codecoach-368f4d281974.herokuapp.com/) and
   select **Create account**. Any email works; passwords need 12+ characters.
2. Open **Roadmap & Practice**, pick an unlocked topic, and submit a solution.
3. Select **My account → Upgrade to Premium** (a free mock toggle) to try the
   AI coach, AI code review, and interview mode.

The [user guide](docs/user_guide.md) walks through every feature.

### Run locally

Install Git, Ruby 4.0.10, Bundler 4.0.19, GNU Make, and Docker, then:

```sh
git clone https://github.com/ianebeckett/csce-606-project-2.git
cd csce-606-project-2
make run            # add OPENAI_API_KEY="your-key" to enable AI features
```

Open <http://127.0.0.1:3000>. If setup fails, see
[troubleshooting](docs/troubleshooting.md).

## Run the tests

```sh
bin/test-fast       # ~10-second check during development
```

The full suite that CI runs, with the coverage and RuboCop gates, is in
[quality checks](docs/quality.md#full-validation).

---

## Grading guide

Each rubric item and where to find it.

### Code and code accessories

| Rubric item | Where to look |
|---|---|
| User stories | Each [Cucumber feature](features/) opens with its user story; all stories are in the [Product backlog](https://github.com/users/ianebeckett/projects/3/views/3) |
| Acceptance tests (Cucumber, happy and sad paths) | [`features/`](features/) |
| Unit tests (RSpec) | [`spec/`](spec/) |
| Coverage ≥ 90% (acceptance, unit, combined) and zero RuboCop offenses | Enforced by the **Quality of Work** job in [CI](.github/workflows/ci.yml); reports are uploaded on each [CI run](https://github.com/ianebeckett/csce-606-project-2/actions); details in [quality checks](docs/quality.md) |
| Comments and commit messages | Rules in [CONTRIBUTING.md](CONTRIBUTING.md) and the [commit template](.gitmessage), enforced by the [message check](.github/workflows/messages.yml); see the [commit log](https://github.com/ianebeckett/csce-606-project-2/commits/main) |
| Branches and pull requests | `main` is protected; features use named branches and are merged through reviewed [pull requests](https://github.com/ianebeckett/csce-606-project-2/pulls?q=is%3Apr+is%3Amerged) using the [PR template](.github/pull_request_template.md) |

### Other documentation

| Rubric item | Where to look |
|---|---|
| Technical documentation: zero to deployed | [Run locally](#run-locally), [configuration](docs/configuration.md), [Heroku deployment](docs/heroku.md) |
| Architecture diagrams | [System architecture](docs/architecture.md), [database ERD](docs/schema.md) |
| User guide | [User guide](docs/user_guide.md) |
| Architecture Decision Records | [`docs/adr/`](docs/adr/) |
| Debug pointers | [Troubleshooting](docs/troubleshooting.md), [background judging](docs/background_judge.md), [C++ compiler diagnostics](docs/cpp-compiler-diagnostics.md) |

### Scrum events

| | Sprint 1 (Oct 20 – Nov 2) | Sprint 2 (Nov 3 – Nov 23) | Sprint 3 (Nov 23 – Dec 7) |
|---|---|---|---|
| Sprint Planning | [Planning](docs/scrum/sprint-1-planning.md) | [Planning](docs/scrum/sprint-2-planning.md) | [Planning](docs/scrum/sprint-3-planning.md) |
| Daily Scrum | [Daily log](docs/scrum/sprint-1-daily-scrum.md) | [Daily log](docs/scrum/sprint-2-daily-scrum.md) | [Issue #62](https://github.com/ianebeckett/csce-606-project-2/issues/62) |
| Sprint Review | [Review](docs/scrum/sprint-1-review.md) | [Review](docs/scrum/sprint-2-review.md) | [Review](docs/scrum/sprint-3-review.md) |
| Sprint Retrospective | [Retrospective](docs/scrum/sprint-1-retrospective.md) | [Retrospective](docs/scrum/sprint-2-retrospective.md) | [Retrospective](docs/scrum/sprint-3-retrospective.md) |

### Scrum artifacts

| Rubric item | Where to look |
|---|---|
| Product Goal | Develop interview problem-solving skills through structured practice, coaching, and retention |
| Product Backlog | [Product backlog view](https://github.com/users/ianebeckett/projects/3/views/3) |
| Product burndown | [Product burndown](docs/scrum/burndown.md#product-burndown) |
| Sprint Backlogs | [Sprint backlog view](https://github.com/users/ianebeckett/projects/3/views/7) and each sprint's planning doc above |
| Sprint burndowns | [Sprint 1–3 burndowns](docs/scrum/burndown.md) |
| Increments | The [live app](https://codecoach-368f4d281974.herokuapp.com/); each sprint review lists its Increments; the Definition of Done gates are in [quality checks](docs/quality.md) |
