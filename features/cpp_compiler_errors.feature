Feature: C++ compiler errors
  As a learner submitting C++
  I want actionable compiler errors shown beside my code
  So that I can correct my solution and resubmit it

  Background:
    Given the six requested Easy problems are available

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
    And no compiler errors are listed under my code
