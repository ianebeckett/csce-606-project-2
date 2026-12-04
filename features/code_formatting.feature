@javascript
Feature: Reformat code in the practice editor
  As a learner
  I want to format my draft and undo the change
  So I can tidy my code while keeping control of my edits

  Background:
    Given the six requested Easy problems are available
    And I am signed in as a "Free" member
    And I have completed the prerequisites for "contains-duplicate"
    And I open the Ruby formatting editor for "contains-duplicate"

  Scenario: Reformat a Ruby draft and undo the change
    Given my formatting draft is "x=1"
    When I click Reformat Code
    Then I should see the formatting message "Code formatted."
    And my formatting draft should show the formatted line "x = 1"
    And no submission has been created
    When I choose Undo from the editor's Edit menu
    Then my formatting draft should be exactly "x=1"

  Scenario: Keep the original draft when Ruby syntax is invalid
    Given my formatting draft is "def broken("
    When I click Reformat Code
    Then I should see the formatting message "Check your Ruby syntax and try again."
    And my formatting draft should be exactly "def broken("

  Scenario Outline: Format a draft in the selected language and undo it
    Given I select the "<language>" tab in the formatting editor
    And I enter "<original>" in the selected source editor
    When I click Reformat Code
    Then the selected source editor should show the formatted line "<formatted>"
    And no submission has been created
    When I choose Undo from the editor's Edit menu
    Then the selected source editor should contain exactly "<original>"

    Examples:
      | language | original                         | formatted                               |
      | Python   | nums=[1,2,3]                     | nums = [1, 2, 3]                        |
      | Go       | func add(a,b int)int{return a+b} | func add(a, b int) int { return a + b } |
      | C++      | int add(int a,int b){return a+b;} | int add(int a, int b) { return a + b; } |

  Scenario Outline: Preserve an invalid draft in the selected language
    Given I select the "<language>" tab in the formatting editor
    And I enter "<original>" in the selected source editor
    When I click Reformat Code
    Then I should see the formatting message "<message>"
    And the selected source editor should contain exactly "<original>"
    And no submission has been created

    Examples:
      | language | original                         | message                                                     |
      | Python   | def broken(                      | Python formatting failed. Check your syntax and try again.  |
      | Go       | func add(                        | Go formatting failed. Check your syntax and try again.      |
      | C++      | int add(int a,int b){return a+;} | C++ formatting failed. Check your syntax and try again.     |