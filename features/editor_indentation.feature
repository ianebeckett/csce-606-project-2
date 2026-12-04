Feature: Keep indentation while editing a solution
  As a learner
  I want predictable indentation while editing a solution
  So I can focus on the algorithm.

  Background:
    Given the six requested Easy problems are available
    And I am signed in as a "Free" member

  Scenario: Submit indented source without JavaScript
    When I open the "python" practice editor
    And I submit this indented source:
      """
      class Solution:
          def containsDuplicate(self, nums):
              return len(set(nums)) != len(nums)
      """
    Then my pending submission keeps the indentation I entered

  Scenario: Recover indented source when the queue is full
    Given the judge queue contains 10 Pending submissions
    When I open the "ruby" practice editor
    And I submit this indented source:
      """
      def contains_duplicate(nums)
        nums.uniq.size != nums.size
      end
      """
    Then I can retry with my indentation intact
