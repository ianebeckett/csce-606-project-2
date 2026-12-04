# C++ Compiler Errors on the Result Page Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Show real `g++` errors, at the learner's own line numbers, under
their code on the result page of a C++ Compilation Error (#107).

**Architecture:** When the C++ compile fails, `judge/runner.rb` compiles a
second file containing only the wrapper header and the learner's code
(`-fsyntax-only`). It parses that output into
`{ "kind", "items" => [{ "line", "column", "message" }] }` and returns it as
`diagnostics` beside the unchanged `Compilation Error` status. In Rails,
`Judge::Submission` sanitizes the field, saves it to a new jsonb column
and picks the message. `attempts/show` renders the errors under numbered
code lines, using a partial extracted from the AI code review page.

**Tech Stack:**
- Ruby 4.0.1, Rails 8.1, PostgreSQL 17;
- GCC 16.2.0 in the judge image;
- RSpec, Cucumber with Capybara.

**Spec:** `docs/superpowers/specs/2026-11-30-cpp-compiler-diagnostics-design.md`

## Global Constraints

- Scope is C++ only. Ruby, Python and Go results are unchanged.
- The verdict stays `Compilation Error` with `outputs: []`. Wrong Answer,
  Runtime Error and Timeout are unchanged.
- No hidden test input, generated harness code, file path or secret may
  reach the page. Diagnostics come only from the learner-only file.
- Show at most **10** diagnostics, with messages of at most **300**
  characters. Show errors only, with no notes or warnings.
- `kind` is one of `"code"`, `"harness"` or `"unknown"`.
- The learner-only check gets its own **5 s** timeout. On timeout or a
  failure to run, use `kind: "unknown"`. Existing runner budgets do not
  change.
- An invalid `diagnostics` field is dropped. It never changes the verdict
  and never turns into Judge Unavailable.
- `error_message` copy, exactly:
  - `code`: `Your code could not be compiled. See the errors under your code.`
  - `harness`: `Your code compiles, but the judge could not call it. Your Solution class needs: <signature>`
  - `unknown`, or no diagnostics: `Your code could not be compiled.`
- When the cap is hit, the page shows `Showing the first 10 errors.`
- The page renders on the server and works without JavaScript. ERB
  escapes every message.
- Commits:
  - capitalized imperative subject of at most 50 characters, with no
    final period;
  - a blank line, then a body wrapped at 72;
  - author `cufomba@tamu.edu`;
  - no Claude attribution lines;
  - never push without the user's OK.
- Quality gates:
  - RSpec, Cucumber and combined coverage of at least 90% each;
  - zero RuboCop offenses.

## Review Focus

1. **CRLF line endings** (browser form posts) must map to the same line
   numbers as LF. Pinned in Task 1, using the `crlf` test.
2. **HTML in compiler messages** (`'operator<<'`, `vector<int>`) must
   display as text, not markup. Pinned in Task 4, using the escaping
   request spec.
3. **More than 10 errors, several on one line, or duplicates** must show
   10 at most, stacked in order, with no duplicates and the cap note.
   Pinned in Task 1 (cap and dedupe) and Task 4 (stacking and note).
4. **A missing closing brace** is reported "at end of input", on the
   learner's last line or one past it. It must show on the last line, not
   be dropped. Pinned in Task 1, using the `clamps end of input` test.
5. **A submission whose page was opened while Pending** reloads into the
   new layout. That is already covered by the server render. Pinned in
   Task 5, by the happy scenario passing through "judging finishes".

---

### Task 1: Judge: learner-only check and diagnostic parser

**Files:**
- Modify: `judge/runner.rb`. Add constants to `Submission`; change
  `call`, `prepare_cpp` and `cpp_source`; add private methods.
- Modify: `features/support/executor.rb`, so the scripted executor
  accepts an optional diagnostic-check call.
- Test: `spec/services/executor_spec.rb`
- Test: `spec/integration/judge_languages_spec.rb`

**Interfaces:**
- Produces, as constants on the judge's `Submission`:
  - `CPP_HEADER`: the exact text before the learner's code in
    `cpp_source`, today 9 lines;
  - `LEARNER_FILE = "learner.cpp"`;
  - `DIAGNOSTIC_TIMEOUT = 5`;
  - `MAX_DIAGNOSTICS = 10`;
  - `MAX_DIAGNOSTIC_MESSAGE = 300`.
- Produces, as the judge's JSON result for a C++ compile failure:

  ```
  { "status" => "Compilation Error", "outputs" => [],
    "diagnostics" => { "kind" => "code"|"harness"|"unknown",
                       "items" => [ { "line" => Integer, "column" => Integer,
                                      "message" => String } ] } }
  ```

  Other languages return no `diagnostics` key.
- Produces, in `features/support/executor.rb`:
  `use_scripted_executor(compilation:, diagnostic_check: nil, &case_results)`.
  When `diagnostic_check` is a `Command::Result`, the fake expects one
  extra call `with(anything, timeout: 5)` right after the failed compile.

- [ ] **Step 1: Write failing executor specs** in a new
  `context "C++ diagnostics"` in `spec/services/executor_spec.rb`. Use a
  cpp payload built from `LanguageSolutions::INVALID.fetch("cpp")`, with
  the code replaced where noted:

```ruby
let(:failed) { Command::Result.new("", "full wrapper error", 1, false, false) }
def check(stderr, status: 1, timed_out: false) = Command::Result.new("", stderr, status, timed_out, false)
def learner_path = "/tmp/codecoach-x/#{Submission::LEARNER_FILE}"

it "maps learner-file errors to the learner's own lines" do
  expect(command).to receive(:call).with(anything, timeout: 15).ordered.and_return(failed)
  expect(command).to receive(:call).with(anything, timeout: 5).ordered do |arguments, timeout:|
    expect(arguments).to include("-fsyntax-only", "-fdiagnostics-plain-output")
    learner = File.read(arguments.last)
    expect(learner).to eq(Submission::CPP_HEADER + payload.fetch("code"))
    expect(learner).not_to include("main(")
    check("#{arguments.last}:12:5: error: expected ';' before 'for'\n" \
          "#{arguments.last}:12:5: note: some note\n")
  end
  header_lines = Submission::CPP_HEADER.lines.count
  expect(executor.call(payload)).to eq(
    "status" => "Compilation Error", "outputs" => [],
    "diagnostics" => { "kind" => "code", "items" => [
      { "line" => 12 - header_lines, "column" => 5, "message" => "expected ';' before 'for'" } ] })
end

it "attributes standard-library errors to the learner's required-from-here line"
# stderr: "#{learner}:15:14:   required from here\n/usr/local/include/c++/16.2.0/bits/stl_algo.h:1914:50: error: no match for 'operator-'\n"
# expect items == [{ "line" => 15 - header_lines, "column" => 14, "message" => "no match for 'operator-'" }]

it "drops library errors with no learner location and never keeps paths"
# stderr: only a stl_algo.h error line -> kind "unknown", items []; JSON.generate(result) excludes "/usr/local" and "/tmp"

it "clamps end of input to the last line"
# code with 4 lines; stderr reports line header_lines + 5 -> item line 4

it "drops lines inside the header or beyond end of input + 1"

it "removes duplicates, caps at 10 items, and trims messages to 300 characters"
# 12 distinct errors plus one duplicate of the first; one 400-char message
# expect items.size == 10, no duplicates, longest message length == 300

it "counts CRLF code lines like LF"
# payload code "class Solution {\r\npublic:\r\n  bool f() { return x; }\r\n};\r\n"; stderr line header_lines + 3 -> item line 3

it "reports a harness mismatch when the learner-only check compiles"
# check returns exit 0 -> "diagnostics" => { "kind" => "harness", "items" => [] }

it "reports unknown when the check times out or the output has no errors"
# check(timed_out: true) and check("garbage") -> kind "unknown", items []

it "leaves other languages without diagnostics"
# a ruby payload with a failing compile -> exactly one call (timeout 15), result has no "diagnostics" key
```

  Also update the existing `"stops after a compilation failure without
  running any cases"` example. For `cpp` only, it now also expects one
  `timeout: 5` call, returning `check("garbage")`, and
  `"diagnostics" => { "kind" => "unknown", "items" => [] }`.

- [ ] **Step 2: Run and verify they fail**

  Run: `bundle exec rspec spec/services/executor_spec.rb`
  Expected: the new examples FAIL (`NameError` for
  `Submission::LEARNER_FILE`, or a missing `diagnostics` key).

- [ ] **Step 3: Implement in `judge/runner.rb`**
  - `cpp_source` builds its top from `CPP_HEADER`, with no change to the
    generated text.
  - On a failed `cpp` compile, `call` returns
    `result(COMPILATION_ERROR, outputs).merge("diagnostics" => cpp_diagnostics(directory, payload))`.
  - `cpp_diagnostics` writes `File.join(directory, LEARNER_FILE)` with
    `CPP_HEADER + code` and runs
    `g++ -std=c++23 -fsyntax-only -fdiagnostics-plain-output <file>` with
    `timeout: DIAGNOSTIC_TIMEOUT`.
  - Exit 0 means `harness`. A timeout or `output_limited` means `unknown`.
    Otherwise parse.
  - Parse each stderr line against
    `/\A(?<file>[^:\n]+):(?<line>\d+):(?<column>\d+):\s+(?<kind>required from here|(?:fatal )?error: (?<message>.*))\z/`:
    - a `required from here` line in the learner file sets the "last
      learner location";
    - an error in the learner file uses its own location;
    - an error in any other file uses the last learner location, or is
      dropped if there is none.
  - Convert lines:
    - subtract `CPP_HEADER.lines.count`;
    - clamp `count + 1` to `count`, where `count` is the learner code's
      `lines.count`;
    - drop anything `< 1` or `> count`.
  - Dedupe on `[line, column, message]`, keep the first 10, and truncate
    messages to 300 characters.
  - No items means `kind: "unknown"`.
  - Match the learner file by `File.basename(file) == LEARNER_FILE`.

- [ ] **Step 4: Update the scripted executor**

  Add the `diagnostic_check:` keyword.
  - Inside the fake runner's `receive(:call)` block, where `language` is
    known, add an ordered
    `expect(command).to receive(:call).with(anything, timeout: 5).and_return(diagnostic_check)`
    after the compile expectation. Do this only when
    `language == "cpp" && diagnostic_check`.
  - `Given("the judge reports a compilation error")` in
    `features/step_definitions/judge_steps.rb` always passes
    `diagnostic_check: executor_result(stderr: "garbage", exit_status: 1)`.
    Non-C++ languages ignore it.
  - The existing outline must stay green for all four languages.

- [ ] **Step 5: Add the real-container checks**

  In `spec/integration/judge_languages_spec.rb`, add a `context "C++
  diagnostics"`:
  - missing `;` on learner line 4 of a `containsDuplicate` solution gives
    `kind: "code"` and an item with `"line" => 4`;
  - a misspelled method name (`containsDuplicat`) gives `kind: "harness"`;
  - with inputs whose first argument contains the distinctive value
    `987654321`, `JSON.generate(result)` does not include `"987654321"`
    for both of the above.

- [ ] **Step 6: Run the tests**

  ```
  bundle exec rspec spec/services/executor_spec.rb
  bundle exec cucumber features/judge.feature
  bin/judge-build && JUDGE_INTEGRATION=1 bundle exec rspec spec/integration/judge_languages_spec.rb
  ```

  Expected: all pass. (Docker must be running for the last command.)

- [ ] **Step 7: Commit**

  ```bash
  git add judge/runner.rb features/support/executor.rb features/step_definitions/judge_steps.rb spec/services/executor_spec.rb spec/integration/judge_languages_spec.rb
  git commit -m "Return C++ compiler errors from the judge" -m "<body: why the learner-only recompile, wrapped at 72>"
  ```

---

### Task 2: Store and sanitize diagnostics in Rails

**Files:**
- Create: `db/migrate/20261130000000_add_compiler_diagnostics_to_attempts.rb`
- Modify: `db/schema.rb`, regenerated by migrating.
- Create: `app/services/judge/diagnostics.rb`
- Modify: `app/services/judge/submission.rb`
- Test: `spec/services/judge_diagnostics_spec.rb` (new)
- Test: `spec/services/submission_spec.rb`

**Interfaces:**
- Consumes: Task 1's `diagnostics` result shape.
- Produces:
  - column `attempts.compiler_diagnostics` (jsonb, nullable);
  - `Judge::Diagnostics.sanitize(raw, code:) -> Hash | nil`, returning
    `{ "kind" => String, "items" => [ { "line" => Integer, "column" => Integer, "message" => String } ] }`
    or `nil` when invalid;
  - `Judge::Diagnostics::MAX_ITEMS = 10`,
    `Judge::Diagnostics::MAX_MESSAGE = 300`,
    `Judge::Diagnostics::KINDS = %w[code harness unknown]`;
  - `Judge::Diagnostics.cpp_signature(problem) -> String | nil`, the
    method line of `Judge::Language.starter_code(problem, "cpp")` without
    its trailing `{`, e.g. `bool containsDuplicate(vector<int>& nums)`.

- [ ] **Step 1: Write failing specs**

  `spec/services/judge_diagnostics_spec.rb`:
  - `sanitize` accepts a valid `code` hash unchanged.
  - It returns `nil` for:
    - a non-Hash;
    - an unknown `kind`;
    - more than 10 items;
    - `line` 0;
    - `line` beyond `code.lines.count`;
    - a non-Integer `column`;
    - a non-String message;
    - a message of 301 characters.
  - It accepts `harness` and `unknown` with empty `items`.
  - `cpp_signature` returns
    `"bool containsDuplicate(vector<int>& nums)"` for `contains-duplicate`
    and `"ListNode* reverseList(ListNode* head)"` for
    `reverse-linked-list`.

  `spec/services/submission_spec.rb`, using a stub runner that returns
  `Compilation Error` plus diagnostics for a cpp attempt:
  - `code`: `compiler_diagnostics` is saved, and `error_message ==
    "Your code could not be compiled. See the errors under your code."`.
  - `harness`: `error_message == "Your code compiles, but the judge could
    not call it. Your Solution class needs: bool containsDuplicate(vector<int>& nums)"`,
    with `compiler_diagnostics["kind"] == "harness"`.
  - Malformed diagnostics (for example `line: 999`) give
    `judge_result == "Compilation Error"`, `compiler_diagnostics == nil`
    and the generic message.
  - Ruby Compilation Error: `compiler_diagnostics == nil`, generic message.

- [ ] **Step 2: Run and verify they fail**

  Run: `bundle exec rspec spec/services/judge_diagnostics_spec.rb spec/services/submission_spec.rb`
  Expected: FAIL (`uninitialized constant Judge::Diagnostics`, or an
  unknown attribute `compiler_diagnostics`).

- [ ] **Step 3: Add the migration**

  `add_column :attempts, :compiler_diagnostics, :jsonb`. Then run
  `bin/rails db:migrate` and
  `RAILS_ENV=test bin/rails db:schema:load`.

- [ ] **Step 4: Implement `Judge::Diagnostics` and update `Judge::Submission#call`**
  - Only for `attempt.language == "cpp"` and a `Compilation Error`:
    sanitize `result["diagnostics"]` against `attempt.code`.
  - Choose `error_message` per the Global Constraints copy. A `harness`
    whose `cpp_signature` is `nil` falls back to the generic message and
    stores `nil` diagnostics.
  - `save_result` gains a `diagnostics: nil` keyword and writes
    `compiler_diagnostics`.

- [ ] **Step 5: Run the specs**

  Run: `bundle exec rspec spec/services`
  Expected: PASS.

- [ ] **Step 6: Commit**

  Subject: `Save sanitized C++ compiler errors`.

---

### Task 3: Shared numbered-code partial

**Files:**
- Create: `app/views/shared/_numbered_code.html.erb`
- Create: `app/views/code_reviews/_suggestion.html.erb`
- Modify: `app/views/code_reviews/show.html.erb:10-25`
- Test: `spec/requests/code_reviews_spec.rb`, which must stay green
  unchanged.

**Interfaces:**
- Produces: `render "shared/numbered_code", code: String, notes_by_line: Hash{Integer => Array}, note_partial: String`.
  It renders `<ol class="review-code">`, one `<li>` per code line, with
  `render note_partial, note: note` for each note on that line, in order.

- [ ] **Step 1: Extract the markup**

  Move the existing per-line loop from `code_reviews/show.html.erb` into
  the partial. Move the suggestion markup into
  `code_reviews/_suggestion.html.erb`, taking a `note:` local. The
  rendered HTML must be identical.

- [ ] **Step 2: Run the specs**

  Run: `bundle exec rspec spec/requests/code_reviews_spec.rb && bundle exec cucumber features/code_review.feature`
  Expected: PASS with no spec edits.

- [ ] **Step 3: Commit**

  Subject: `Extract numbered code lines into a partial`.

---

### Task 4: Show the errors on the result page

**Files:**
- Create: `app/views/attempts/_compiler_error.html.erb`
- Modify: `app/views/attempts/show.html.erb`, in the result card and the
  "Submitted … code" block.
- Modify: `app/assets/stylesheets/application.css`, adding
  `.compiler-error` styling next to `.review-suggestion`.
- Test: `spec/requests/compiler_diagnostics_spec.rb` (new)

**Interfaces:**
- Consumes: `attempt.compiler_diagnostics` (Task 2) and the
  `shared/numbered_code` partial (Task 3).
- Produces: each item rendered as
  `<div class="compiler-error">Line 4, column 12: <message></div>`.

- [ ] **Step 1: Write failing request specs**

  Create cpp attempts directly with `judge_result: "Compilation Error"`
  and `compiler_diagnostics` set, then `get attempt_path(attempt)`:
  - `code` with two items on line 2 and one on line 4: the body has
    `ol.review-code`, and under the 2nd `li` two `.compiler-error` in
    order, starting "Line 2, column 5: …". The card says `3 errors`.
  - A message `"no match for 'operator<<' (operand types are std::vector<int>)"`:
    the body contains `&lt;&lt;` and `vector&lt;int&gt;`, and no raw
    `<int>`.
  - 10 items: the card shows `Showing the first 10 errors.`
  - `harness`: no `ol.review-code`; the `error_message` hint is shown; the
    plain `pre.saved-code` is still there.
  - `compiler_diagnostics: nil`, as on older attempts: the page is
    unchanged (`pre.saved-code`, generic message).
  - Another user's attempt: 404, as today.

- [ ] **Step 2: Run and verify they fail**

  Run: `bundle exec rspec spec/requests/compiler_diagnostics_spec.rb`
  Expected: FAIL (no `ol.review-code` or `.compiler-error`).

- [ ] **Step 3: Implement the view**

  When `kind == "code"` and there are items:
  - in the card: `pluralize(items.size, "error")`, then the cap note when
    `items.size == 10`;
  - replace `pre.saved-code` with
    `render "shared/numbered_code", code: @attempt.code, notes_by_line: items.group_by { _1["line"] }, note_partial: "attempts/compiler_error"`.

  Otherwise keep the current markup.

- [ ] **Step 4: Run the specs**

  Run: `bundle exec rspec spec/requests`
  Expected: PASS.

- [ ] **Step 5: Commit**

  Subject: `Show C++ compiler errors under the code`.

---

### Task 5: Acceptance scenarios

**Files:**
- Modify: `features/judge.feature`
- Modify: `features/step_definitions/judge_steps.rb`
- Create: `features/cpp_compiler_errors.feature`
- Create: `features/step_definitions/cpp_compiler_error_steps.rb`

**Interfaces:**
- Consumes: Task 1's `use_scripted_executor(diagnostic_check:)` and
  `Submission::LEARNER_FILE`.

- [ ] **Step 1: Update the existing outline**

  In `features/judge.feature`, remove the `cpp` row from "Show a concise
  compilation error". C++ is now covered by the new feature. Keep
  `ruby`, `python` and `go`.

- [ ] **Step 2: Write the new feature** (3–8 declarative steps each,
  with unique step text):

```gherkin
Feature: C++ compiler errors
  Scenario: See a C++ error under my line, fix it, and pass
    Given I am signed in as a "Free" member
    When I submit C++ code missing a semicolon on line 4
    And judging finishes
    Then I see the "Compilation Error" verdict and a passed-case count
    And I see the compiler error under line 4 of my code
    When I resubmit the corrected C++ code
    Then I see an "Accepted" result with every predefined case passed
    And no compiler errors are shown

  Scenario: Get a signature hint when my method name is wrong
    Given I am signed in as a "Free" member
    When I submit C++ code with a misspelled method name
    And judging finishes
    Then I am told the Solution class needs "bool containsDuplicate(vector<int>& nums)"
    And no hidden test input appears on the page

  Scenario: Still see the verdict when the error list is unreadable
    Given I am signed in as a "Free" member
    And the judge returns an unreadable C++ error list
    When I submit invalid "cpp" syntax
    And judging finishes
    Then I see the "Compilation Error" verdict and a passed-case count
    And the page says that my code could not be compiled
```

- [ ] **Step 3: Write the step definitions**

  Unless `JUDGE_INTEGRATION=1` (then use the real judge, like the
  existing steps):
  - The scripted executor's `diagnostic_check` returns stderr with
    `"/tmp/x/learner.cpp:#{header + 4}:5: error: expected ';' before 'return'"`
    for scenario 1, and exit status 0 for scenario 2.
  - Scenario 3 stubs `Judge::Runner.build` with an `instance_double`
    returning
    `{"status"=>"Compilation Error","outputs"=>[],"diagnostics"=>{"kind"=>"code","items"=>[{"line"=>999,"column"=>1,"message"=>"x"}]}}`.
  - "No hidden test input appears" asserts that no hidden test case
    input, as `JSON.generate(tc.input["args"].first)`, appears in
    `page.text`.

- [ ] **Step 4: Run the features**

  Run: `bundle exec cucumber features/cpp_compiler_errors.feature features/judge.feature`
  Expected: all scenarios pass.

- [ ] **Step 5: Commit**

  Subject: `Add C++ compiler error scenarios`.

---

### Task 6: Docs and full verification

**Files:**
- Modify: `docs/user_guide.md`, adding a "C++ compiler errors" subsection
  under "Practice and review a submission". Explain the errors under
  lines, the signature hint, and the 10-error cap.
- Create: `docs/cpp-compiler-diagnostics.md`, a short technical note on
  the learner-only check, the result contract, the safety argument and
  the deploy order (migrate, deploy the app, release the judge image).

- [ ] **Step 1: Write both docs**, following the design's wording.

- [ ] **Step 2: Run the full quality gates** (Docker running, image
  rebuilt):

  ```
  bin/rubocop
  bundle exec rspec
  bundle exec cucumber --no-profile --strict
  ```

  Then use the combined-coverage command in `docs/quality.md`.

  Expected:
  - zero offenses;
  - 0 failures;
  - RSpec, Cucumber and combined line coverage each at least 90%.

- [ ] **Step 3: Check it in a browser** (`bin/dev`, plus
  `QUEUE=judge bin/rails jobs:work` and `bin/judge-build`). Submit a C++
  solution missing a `;`. Check the errors appear under the right line
  with JavaScript on, and again with it off.

- [ ] **Step 4: Commit**

  Subject: `Document C++ compiler errors`.

Deployment is outside this plan. It needs the user's OK and Ian's Heroku
access: migrate, deploy the app, then release the judge image. Record the
release commit, the URL and the checks on #107.
