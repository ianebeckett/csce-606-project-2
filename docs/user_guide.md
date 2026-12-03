# User Guide

Create an account or sign in, then open **Roadmap & Practice**. Free and Premium
members have the same access to the roadmap and online judge. These pages work
with JavaScript disabled.

## Choose a problem

The roadmap shows each topic's prerequisites and your current state:

- **Locked:** At least one prerequisite has not been mastered. Complete its
  problems first; direct links and submissions cannot bypass the lock.
- **In Progress:** The topic is unlocked and still has unsolved problems. An
  unlocked topic with no problems also stays In Progress.
- **Mastered:** Every problem in the unlocked topic has an Accepted submission
  from your account. Empty topics are never mastered.

Select an unlocked topic to see its curated problems, difficulty, and completion
status. **Not solved** means you have no Accepted submission for that problem.
**Accepted** means you have completed it; later unsuccessful retries do not
erase that completion. Another member's work never changes your progress.

Start with **Arrays & Hashing**. Mastering it unlocks **Two Pointers**, **Stack**,
**Binary Search**, **Linked List**, **Dynamic Programming**, **Math & Bit
Manipulation**, and **Greedy**. Master **Two Pointers** to unlock
**Sliding Window**. Empty topics explain that no problems are available yet.

Each topic holds three to five Easy problems, and a topic is mastered only when
all of them are Accepted. To practice in any order, open **My account** and
select **Unlock all problems**.

## Practice and review a submission

Open a problem, read its statement and examples, and select Ruby 4.0.1,
Python 3.15.2, Go 1.27.3, or C++23 with GCC 16.2.0. Complete the supplied method
and submit the solution to run the predefined cases. Language selection and
submission work with JavaScript disabled. The result shows the fixed runtime,
verdict, passed-case count, and saved source code. A problem must have at least
five cases before it can be judged.

With JavaScript enabled, the practice editor and the unlocked interview editor
highlight the selected language. **Tab** indents the current line or selected
lines by four spaces in Python and two in Ruby, Go, and C++. **Shift+Tab**
removes up to that many leading spaces or one leading tab. **Enter** copies
the current line's leading whitespace. Press **Esc** before **Tab** or
**Shift+Tab** to move focus out of the editor. Use the browser's usual undo
and redo shortcuts. **Ctrl+Enter** or **Cmd+Enter** submits when the Submit
button is available.

If highlighting is unavailable or JavaScript is disabled, you can still edit
and submit plain text. Selecting another language loads that language's saved
or starter code. Submit your current work before switching if you want to keep
it.

Write only the requested method or function. The judge supplies `ListNode` and
common standard-library names. C++ includes the pinned GCC `bits/stdc++.h`
prelude, Go combines the function with common package imports, Python supplies
names such as `Counter`, `deque`, `heapq`, `bisect`, and `math`, and Ruby loads
`Set`. The starter code therefore needs no import or include lines.

An Accepted solution updates your roadmap immediately. Wrong Answer,
Compilation Error, Runtime Error, and Timeout use concise messages without
compiler output or stack traces. They leave the problem unsolved unless you
previously solved it. If the judge is unavailable, your submitted code is saved
so you can retry later.

Use **My submissions** to revisit your own attempts. **Try this problem again**
restores your latest submitted code. Sign out when finished.

### C++ compiler errors

If your C++ code does not compile, the result page shows your submitted code
with a number beside each line. Each compiler error appears under the line it
belongs to, for example "Line 4, column 12: expected ';' before 'return'". The
card also says how many errors there were. This works without JavaScript.

The compiler sometimes reports a missing `;` on the next line, because it only
notices the problem when it reaches the next piece of code. If an error points
at a line that looks fine, check the end of the line above it.

If your code uses preprocessor features other than standard library
`#include <...>` lines, `#define`, `#undef` and `#if`, the page shows a general
"could not be compiled" message instead of line-by-line errors.

If your code compiles on its own but the judge cannot call it, the page shows
the signature your `Solution` class needs. Compare it with your method name,
parameters, and return type.

At most 10 errors are shown, and the page says "Showing the first 10 errors."
when there are more. Fix the first errors and submit again, since later ones are
often caused by earlier ones. If no errors can be shown, you see "Your code
could not be compiled." Ruby, Python, and Go keep their short messages.

## Choose your coach (Premium)

The Socratic coach on each problem speaks as **Senior SWE** by default. Select
**Switch to Senior Grug** at the top of the coach panel, or on **My account**,
to be coached in the voice
of the grug-brained developer instead: short plain words and a deep distrust
of complexity. The coaching steps, the questions, and the editor lock are the
same for both coaches; only the wording changes. The switch applies to your
next message, including conversations you started today, and you can switch
back at any time with **Switch to Senior SWE**.

**Start over**, to the right of **Send**, clears today's conversation with the
coach and resets the editor to the starter code. Your past submissions are kept.

## AI code review (Premium)

After you submit a solution, Premium members can ask an AI reviewer for feedback on it. The review covers correctness, time and space complexity, missed edge cases, and code style problems.

### Getting a review

1. Submit a solution to any problem.
2. On the submission page, click **Get AI code review**.
3. The review page shows:
   - a **Summary** of how your solution does, with its time and space complexity;
   - **your code with line numbers**, with each suggestion placed directly under the lines it refers to;
   - **General suggestions** that apply to the whole solution, if there are any.

Each suggestion is labeled with its type (Correctness, Complexity, Edge case, or Anti-pattern) and the lines it refers to.

![AI code review of a Contains Duplicate solution, with a complexity suggestion under the nested loop](images/ai-code-review.png)

A correct and efficient solution may get no specific suggestions. AI feedback can be wrong, so treat it as a starting point rather than a final verdict.

### If the review is unavailable

If the AI service is down or sends back something the app can't use, you'll see "AI code review is unavailable right now." Your submitted code is saved, so you can try again later.

### Free members

Free members see "AI code review is available to Premium members." on the submission page instead of the review button. Everything else, including submitting solutions and seeing judge results, works the same.

![A Free member's submission page, showing the Premium notice instead of the review button](images/ai-code-review-free-member.png)

## Interview mode (Premium)

Interview mode lets Premium members rehearse a real coding interview. You start from a deliberately vague problem, ask clarifying questions, explain a plan, and adapt when the interviewer changes a requirement.

### Starting an interview

1. Open any problem that has interview content.
2. Click **Practice as an interview**.
3. The interview page shows the vague statement, your conversation with the interviewer, a message box, and a note that the editor is locked.

Leaving and coming back the same day resumes the same interview.

### The three stages

1. **Clarify.** Ask questions about the problem. The interviewer answers only what you ask. Once you have asked about enough of the missing details, the interviewer asks for your plan, and the page lists what you have learned so far.
2. **Strategy.** Describe your approach. When the interviewer judges it sound for the requirements, it posts a changed requirement, and the page then shows the full problem statement and examples.
3. **Twist.** Explain how you would adapt your solution. When the interviewer is satisfied, the editor unlocks.

The interviewer never writes code for you, and it does not hand out details you have not asked about.

![An interview for Contains Duplicate at the twist stage: the interviewer has changed the list size, the full problem is shown, and the editor is still locked](images/interview-mode.png)

### Coding

Once the editor is unlocked, submit your solution on the interview page. The usual judge runs it against the problem's tests, and the result page is the same as for any other submission. Finishing the interview also unlocks the editor on the normal problem page for that day.

### If the interviewer is unavailable

If the AI service is down or sends back something the app can't use, you'll see "The interviewer is unavailable right now. Your message is saved, and the editor is unlocked." Your message stays in the conversation and you can start coding right away.

### Free members

Free members who try to open an interview are sent back to the problem page with "The interviewer is a Premium feature." Everything else works the same.
