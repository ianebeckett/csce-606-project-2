# #107: C++ compiler errors on the result page (design)

Issue: #107 (Sprint 3, Nov 23 – Dec 5, 2026). Owner: Chibuzo.

## Why

When C++ fails to compile, learners see only "Your code could not be
compiled." They have to guess what is wrong. #107 asks for the compiler's
real complaint, pointing at their own lines, so they can fix the code and
resubmit.

The judge hides compiler output on purpose (#87). The C++ wrapper pastes
the hidden test inputs into a generated `main()`, so raw `g++` output can
reveal them. This design shows real errors without that risk.

## Goals

- A C++ Compilation Error shows each compiler error with its line and
  column in the learner's own code, under that line on the result page.
- If the code compiles alone but not with the test harness (for example a
  misspelled method name), show a hint naming the signature the problem
  expects.
- Otherwise, show a plain fallback: the current generic message.
- The verdict stays Compilation Error, the submitted code is kept, and
  Wrong Answer, Runtime Error and Timeout are unchanged.
- It works without JavaScript, on the Docker judge and the Heroku judge.
- Meets the #107 Definition of Done:
  - happy and sad Cucumber paths, and FIRST RSpec examples;
  - RSpec, Cucumber and combined coverage of at least 90% each;
  - zero RuboCop offenses;
  - docs updated;
  - deployed, with the release commit, URL and checks recorded.

## Non-goals

- Ruby, Python and Go errors. They keep their current messages. The same
  approach could extend to Go later.
- Showing errors on the problem page or inside the editor while typing.
- Compiler warnings. Only errors are shown.

## Anti-goals (a failure even if it "works")

- Any hidden test input, generated harness code, file path or secret
  appears on the page.
- An error points at the wrong line. Showing no line is better than the
  wrong one.
- A malformed or oversized error list turns the verdict into Judge
  Unavailable or breaks the page.

## Approaches considered

- **A. Raw `g++` output to Rails, cleaned up there.** Rejected. Rails
  would need the judge's wrapper layout, and raw output carrying hidden
  inputs would travel back through the Heroku path.
- **B. The judge filters the full compile's output to the learner's
  lines.** Rejected. A filter bug could still leak hidden-input text, and
  errors at the generated call site only get a generic message.
- **C. Chosen: on failure, compile the learner's code without the
  harness.** That compile contains only the standard header and the
  learner's code, so its output cannot mention hidden inputs. Its line
  offset is fixed. If it succeeds, the failure must be in how the code
  fits the harness, which gives the signature hint. The cost is one extra
  compile (about 0.7 s measured) on failed C++ submissions only.

## How it works

### Judge (`judge/runner.rb`)

1. Move the fixed top of the C++ wrapper into one constant (the
   `#include`, `using namespace std;` and `struct ListNode`). Both
   `cpp_source` and the new check use it, so the line offset is computed,
   never hard-coded.
2. When the C++ compile fails, write a second file containing that header
   plus the learner's code, and run:

   ```
   g++ -std=c++23 -fsyntax-only -fdiagnostics-plain-output
   ```

   Use the same compile timeout and output limits as the normal compile.
3. **If the check fails,** parse its output:
   - Lines of the form `<learner file>:<line>:<col>: error: <message>` (or
     `fatal error`) become diagnostics.
   - An error located in a standard-library header is attributed to the
     most recent `<learner file>:<line>:<col>: required from here` line,
     if there is one; otherwise it is dropped. (GCC 16's SARIF output
     leaves out "required from here", so plain text is used.)
   - Notes and warnings are dropped.
   - The line becomes `line - header lines`. Drop it if it falls outside
     the learner's code.
   - File names and paths are never kept. Messages are trimmed to 300
     characters, with at most 10 diagnostics.
   - Result: `"diagnostics": { "kind": "code", "items": [ { "line", "column", "message" } ] }`.
   - If nothing parses, use `"kind": "unknown"`.
4. **If the check passes:** `"kind": "harness"`, with no items.
5. **If the check times out or fails to run:** `"kind": "unknown"`.
6. The status stays `Compilation Error`, with `outputs: []`.

### Rails

- **Contract.** Accept an optional `diagnostics` field in the result
  checks of `DockerRunner`, `RemoteRunner` and `HerokuDynoRunner`. Use one
  shared validator, e.g. `Judge::Diagnostics.sanitize(raw, code:)`:
  - `kind` must be one of `code`, `harness` or `unknown`;
  - at most 10 items;
  - `line` must be a positive integer no larger than the code's line
    count;
  - `column` must be a positive integer;
  - `message` must be a string of at most 300 characters.

  If the field is invalid, drop it and keep the verdict. Never turn it
  into Judge Unavailable.
- **Storage.** Add a nullable `attempts.compiler_diagnostics` jsonb
  column. Older attempts stay `nil` and display as before.
- **`Judge::Submission`.** On a C++ Compilation Error, save the sanitized
  diagnostics. Set `error_message` as follows:
  - `code`: "Your code could not be compiled. See the errors under your
    code."
  - `harness`: "Your code compiles, but the judge could not call it. Your
    `Solution` class needs: `<signature>`". The signature is the method
    line from `Judge::Language.starter_code(problem, "cpp")`.
  - `unknown`: the current generic message.
- **Result page** (`attempts/show`). When `code` diagnostics exist:
  - the card says how many errors there are;
  - "Submitted C++ code" becomes a numbered list, reusing the
    line-numbered layout from the AI code review page;
  - each error sits under its line as "Line 4, column 12: …".

  ERB escapes every message. Server-rendered only; the page's existing
  reload-when-judged script then shows them.
- **Clearing old errors.** Each submission is its own row, so a fixed
  resubmission simply has no diagnostics.

## Coordination

`judge/runner.rb`, the result contract and the Heroku runner are Han Ru's
(Future-Outlier). Share this design with them before building.
Deploying needs the **judge image** rebuilt and released on Heroku, not
just a normal app deploy. The Nov 17 v19 deploy broke judging that way.

## Testing

- **RSpec:**
  - diagnostic parsing: offset, header errors attributed to "required
    from here", dropping out-of-range lines, path stripping, caps;
  - the sanitizer;
  - `Submission` saving each kind;
  - runner contract acceptance and rejection;
  - a real-container check that a hidden input value never appears in the
    returned diagnostics;
  - a request spec for the rendered page.
- **Cucumber:**
  - **Happy:** submit C++ with a missing `;`, see the error under that
    line, fix it, resubmit, and get Accepted with no errors shown.
  - **Sad:** a misspelled method name shows the signature hint and no
    hidden input text.
  - **Sad:** a judge reply with malformed diagnostics still shows
    Compilation Error and the code.
- Check in a browser with JavaScript on and off.

## Calls made while writing this (check these)

- The errors are shown on the result page (Chibuzo's choice), using
  approach C (Chibuzo's choice).
- The scope is C++ only; Go is a possible follow-up.
- Limits: 10 errors, 300 characters each, errors only.
- Errors in standard-library headers are attributed to the learner's
  "required from here" line, or dropped.
- Storage is a new jsonb column, not text packed into `error_message`.

## Settled during review (builder questions)

- **Timeouts.**
  - The learner-only check gets its own 5 s budget. On timeout it returns
    `kind: unknown`.
  - Its cost fits the existing outer limits: on a failed compile no cases
    run, so the worst case is compile (15 s) plus check (5 s), 20 s in
    total.
  - Every outer limit is higher: Docker, Remote and Heroku allow
    15 + 4 per case + overhead, which is at least 40 s, and the pooled
    Heroku session allows 55 s. No runner budgets change.
- **Runner contract.**
  - `DockerRunner` and `RemoteRunner` already return the parsed hash
    whole, so an extra `diagnostics` key passes through. `HerokuDynoRunner`
    does the same.
  - The runners' `valid_result?` checks stay as they are.
  - `Judge::Diagnostics.sanitize` runs once, in `Judge::Submission`, which
    is the single place diagnostics are trusted.
  - The field name and shape here are the proposal to share with Han Ru;
    a heads-up is enough, so building is not gated on a sign-off.
- **The learner-only file.**
  - It is the wrapper header plus the learner's code, exactly as it
    appears in the full wrapper.
  - `buildList` and `writeOutput` are defined *after* the learner's code in
    the real wrapper too, so a learner calling them fails there as well.
    Reporting that as a `code` error is correct.
  - The line bound is `attempt.code.lines.count` in Rails and the same
    split in the judge. Ruby's `lines` and g++ both count CRLF and a
    missing final newline the same way.
- **Signature hint.**
  - The C++ starter is always generated from one template, with exactly
    one method line, `<return> <name>(<params>) {`.
  - Take that line without the `{`. If it can't be found, fall back to
    `unknown`.
  - Showing the expected signature is fine, because it is already in the
    starter code.
- **Result page.**
  - Extract the code review page's numbered-lines markup into a shared
    partial, and use it for both pages.
  - Show the numbered layout only when `code` diagnostics exist; otherwise
    keep the plain `<pre>`.
  - Several errors on one line stack under it in compiler order.
  - The count reflects the errors shown. If the 10-error cap was hit, add
    "Showing the first 10 errors."
- **Tests.**
  - The malformed-diagnostics Cucumber path stubs `Judge::Runner.build`
    (as `features/support/executor.rb` already does), so the sanitizer and
    `Submission` run for real.
  - The real-container leak check joins the existing Docker judge specs,
    which already build the image in CI.
- **Deploy order.**
  1. Run the migration (one nullable column, safe while the old code
     runs).
  2. Deploy the app.
  3. Release the judge image.

  Either half running alone is safe: the new app with the old judge gets
  no `diagnostics` (`nil`), and the old app ignores the extra key.

## Amendment after final review

The final review showed that learner code can read container files through
the check: `#embed "/path"` inside a template argument list prints the file's
bytes in the error message, and `#line N "/x/learner.cpp"` or a path like
`/usr/../tmp/x` can make another file's error look like the learner's or a
system header's. So:

- The check runs only when the code passes an allow-list: no control
  characters other than tab, LF and CR (g++ treats NUL as a space, so
  backslash + NUL + newline splices `%` and `:` into `%:`); no line splices;
  no `__has_include`, `__has_embed`, `_Pragma` or `\u`/`\U`/`\N` escapes;
  and every line containing `#`, `%:` or `??=` is exactly `#include <name>`
  with a name from a fixed list of standard headers (other image headers use
  computed includes a learner `#define` could steer), `#define`/`#undef NAME
  ...` (no `#` after the name),
  or `#if`/`#ifdef`/`#ifndef`/`#elif`/`#else`/`#endif`. Otherwise the result
  is `unknown`, and the verdict does not change.
- A non-learner file counts as a system header only when its path has no `..`
  segment and its expanded path starts with `/usr/local/include/`,
  `/usr/include/` or `/usr/lib/gcc/`.
- The check is also skipped when the normal compile timed out, returns
  `unknown` if it raises a system or IO error, and strips its own temp
  directory from messages.

## Left to the builder

- Exact parsing code and constant names.
- The CSS for errors under lines.
- Exact wording of the error count.
