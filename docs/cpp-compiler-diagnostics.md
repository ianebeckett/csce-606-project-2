# #107: C++ compiler errors (technical note)

Full design: [superpowers/specs/2026-11-30-cpp-compiler-diagnostics-design.md](superpowers/specs/2026-11-30-cpp-compiler-diagnostics-design.md).

## Why a second compile

The C++ wrapper pastes hidden test inputs into a generated `main()`, so raw
`g++` output from the real compile could reveal them. When that compile fails,
`judge/runner.rb` instead compiles only the learner's code (the fixed
`CPP_HEADER` plus the code, no harness) in its own fresh temp dir with:

```
g++ -std=c++23 -fsyntax-only -fdiagnostics-plain-output
```

It uses a 5 second timeout. That file cannot mention hidden inputs. The cost is
one extra compile on failed C++ submissions only.

## Preprocessor allow-list

Learner directives can pull other files into an error message: `#embed`
prints a file's bytes in a template argument list, and `#line` can forge an
error's file name. So the check is skipped (`unknown`) unless the code passes
`safe_for_diagnostics?`:

- no control characters other than tab, LF and CR (g++ reads NUL as a space,
  so a backslash, NUL, then a line break is a splice);
- no line splices (a backslash, optional spaces, then a line break);
- none of `__has_include`, `__has_embed`, `_Pragma`, or a `\u`, `\U` or `\N`
  escape (g++ reads `_\u0050ragma` as `_Pragma`);
- every line (split at CRLF, LF or a lone CR, which g++ also treats as a line
  break) that contains `#`, `%:` or `??=` is, once trimmed, exactly one of:
  - `#include <name>`, where the name is on `ALLOWED_INCLUDES`:
    `bits/stdc++.h`, the common C++23 standard library headers and a few C
    headers (`assert.h`, `math.h`, ...). Other headers in the image, such as
    freetype's, use computed `#include MACRO` lines that a learner `#define`
    could steer;
  - `#define NAME ...` or `#undef NAME`, with no `#`, `%:` or `??=` after the
    name;
  - `#if`, `#ifdef`, `#ifndef`, `#elif`, `#else` or `#endif`, with no `#`, `%`
    or `?` after it.

Anything else (quoted includes, `#include_next`, `#pragma`, `#line`, `#embed`,
`%:` digraphs, a `#` in a string or comment) gets the general message. Such
false positives are accepted. The normal compile and the verdict do not
change.

## Result contract

The judge result may carry `diagnostics`:

```json
{ "kind": "code", "items": [ { "line": 4, "column": 12, "message": "..." } ] }
```

- `code`: the learner's code fails alone. Items are errors only, at most 10,
  300 characters each, lines renumbered to the learner's code. An error in a
  system header is attributed to the learner's "required from here" line;
  errors in any other file are dropped. A system header is a path with no
  `..` segment that, once expanded, starts with `/usr/local/include/`,
  `/usr/include/` or `/usr/lib/gcc/`. File paths are never kept, and the
  check's temp directory is removed from messages.
- `harness`: the code compiles alone, so the failure is in how it fits the
  harness. No items.
- `unknown`: nothing parsed; the check timed out, hit the output limit or
  failed to run; or the check was skipped because the normal compile timed out
  or the code failed the allow-list.

`Judge::Diagnostics.sanitize` validates it for every runner (Docker, remote,
Heroku dyno). An invalid field is dropped and the verdict stays Compilation
Error; it never becomes Judge Unavailable.

## Rails side

`Judge::Submission` saves the sanitized value in `attempts.compiler_diagnostics`
(nullable jsonb; older attempts stay `nil`) and sets `error_message`:

- `code`: "Your code could not be compiled. See the errors under your code."
- `harness`: "Your code compiles, but the judge could not call it. Your
  Solution class needs: <signature>"
- `unknown`: "Your code could not be compiled."

The result page renders the code as numbered lines with each error under its
line, "N errors", and "Showing the first 10 errors." at the cap. ERB escapes
every message. It is server-rendered, so it works without JavaScript.

## Deploy order

1. Run the migration (`attempts.compiler_diagnostics`).
2. Deploy the app.
3. Release the judge image.

A normal app deploy does not update the judge. That is what broke judging on
Nov 17, so do not skip step 3. Record the release commit, the URL, and the
checks on #107.
