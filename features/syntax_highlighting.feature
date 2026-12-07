Feature: Read code in the practice and interview editors
  As a learner
  I want language-appropriate highlighting without losing my source
  So that I can read and debug my solution

  Background:
    Given the six requested Easy problems are available

  Scenario Outline: Submit unfinished practice code without JavaScript
    Given I am signed in as a "Free" member
    When I open the "<language>" practice editor
    And I submit unfinished source containing markup
    Then my unfinished source and selected language are saved unchanged

    Examples:
      | language |
      | ruby     |
      | python   |
      | go       |
      | cpp      |

  Scenario: Keep unfinished source when the queue is full
    Given I am signed in as a "Free" member
    And the judge queue contains 10 Pending submissions
    When I open the "python" practice editor
    And I submit unfinished source containing markup
    Then the editor retains the unchanged source after the queue rejects it

  Scenario: Highlighting does not bypass the interview lock
    Given I am signed in as a "Premium" member
    And the interviewer accepts my answers
    When I start the interview for "Contains Duplicate"
    Then the locked interview has no highlighting editor
    When I ask the interviewer "What are the inputs?"
    And I tell the interviewer "I would compare each pair."
    And I tell the interviewer "I would use a set."
    Then the unlocked interview offers the Ruby highlighting editor
