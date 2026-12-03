JUDGE_PROBLEMS = [
  {
    topic: "Arrays & Hashing", slug: "contains-duplicate", title: "Contains Duplicate", number: 217,
    description: "Return true when an integer occurs more than once in nums; otherwise return false. The array contains 1 to 100,000 integers, each between -1,000,000,000 and 1,000,000,000.",
    interview: {
      prompt: "Given a short list of numbers, tell me whether any number repeats.",
      details: [
        { key: "size", fact: "1 to 100,000 numbers" },
        { key: "range", fact: "values between -10^9 and 10^9" },
        { key: "output", fact: "return true/false, not the duplicates" }
      ],
      twist: "Actually, the list can hold up to 100,000 numbers. Does your approach still work?"
    },
    method_name: "contains_duplicate", arguments: "nums",
    cases: [
      [ [ [ 1, 2, 3, 1 ] ], true ], [ [ [ 1, 2, 3, 4 ] ], false ], [ [ [ 1 ] ], false ],
      [ [ [ -1, -2, -1 ] ], true ], [ [ [ 0, 0 ] ], true ], [ [ [ 1_000_000_000, -1_000_000_000, 0 ] ], false ]
    ]
  },
  {
    topic: "Two Pointers", slug: "valid-palindrome", title: "Valid Palindrome", number: 125,
    prerequisites: [ "Arrays & Hashing" ],
    description: "Ignore punctuation and spaces, compare ASCII letters without case, and keep digits. Return whether the remaining characters read identically in both directions. The input has 1 to 200,000 printable ASCII characters.",
    interview: {
      prompt: "Given a lowercase word, tell me whether it reads the same forwards and backwards.",
      details: [
        { key: "input", fact: "a single lowercase word at first" },
        { key: "output", fact: "return true or false" },
        { key: "size", fact: "up to 200,000 characters" }
      ],
      twist: "Actually, the input will be full sentences with mixed case, spaces, punctuation and digits. Ignore anything that is not a letter or digit. How does that change your approach?"
    },
    method_name: "is_palindrome", arguments: "s",
    cases: [
      [ [ "A man, a plan, a canal: Panama" ], true ], [ [ "race a car" ], false ], [ [ " " ], true ],
      [ [ "0P" ], false ], [ [ "a" ], true ], [ [ "ab_a" ], true ]
    ]
  },
  {
    topic: "Stack", slug: "valid-parentheses", title: "Valid Parentheses", number: 20,
    prerequisites: [ "Arrays & Hashing" ],
    description: "Check a string made only of round, square, and curly brackets. Return true only when every closing bracket matches the most recent unmatched opening bracket and no opening bracket remains. The string has 1 to 10,000 characters.",
    interview: {
      prompt: "Given a string containing only round brackets, tell me whether they are balanced.",
      details: [
        { key: "input", fact: "only ( and ) characters" },
        { key: "output", fact: "return true or false" },
        { key: "size", fact: "1 to 10,000 characters" }
      ],
      twist: "Actually, the string can also contain square and curly brackets, and each closing bracket must match the most recent unmatched opener. How do you handle that?"
    },
    method_name: "is_valid", arguments: "s",
    cases: [
      [ [ "()" ], true ], [ [ "()[]{}" ], true ], [ [ "(]" ], false ],
      [ [ "([])" ], true ], [ [ "([)]" ], false ], [ [ "[" ], false ]
    ]
  },
  {
    topic: "Binary Search", slug: "binary-search", title: "Binary Search", number: 704,
    prerequisites: [ "Arrays & Hashing" ],
    description: "Find target in an increasing array of distinct integers. Return its zero-based index, or -1 when absent. Use O(log n) time. The array has 1 to 10,000 values, with values and target strictly between -10,000 and 10,000.",
    interview: {
      prompt: "Given a short sorted list of distinct integers and a target, tell me where the target is.",
      details: [
        { key: "order", fact: "sorted in increasing order, no duplicates" },
        { key: "output", fact: "zero-based index, or -1 if absent" },
        { key: "size", fact: "only a handful of values" }
      ],
      twist: "Actually, the list can hold up to 10,000 values, and your solution must run in O(log n) time. Does your approach meet that?"
    },
    method_name: "search", arguments: "nums, target",
    cases: [
      [ [ [ -1, 0, 3, 5, 9, 12 ], 9 ], 4 ], [ [ [ -1, 0, 3, 5, 9, 12 ], 2 ], -1 ],
      [ [ [ 5 ], 5 ], 0 ], [ [ [ 5 ], 1 ], -1 ], [ [ [ 1, 2, 3 ], 1 ], 0 ], [ [ [ 1, 2, 3 ], 3 ], 2 ]
    ]
  },
  {
    topic: "Sliding Window", slug: "maximum-average-subarray-i", title: "Maximum Average Subarray I", number: 643,
    prerequisites: [ "Two Pointers" ],
    description: "Among all consecutive groups of exactly k elements in nums, return the largest average. Absolute error must be less than 0.00001. The array has at most 100,000 integers between -10,000 and 10,000, and 1 <= k <= nums.length.",
    interview: {
      prompt: "Given a list of integers where k is always 2, find the largest average of any two consecutive elements.",
      details: [
        { key: "window", fact: "exactly k consecutive elements, with k = 2" },
        { key: "values", fact: "integers between -10,000 and 10,000" },
        { key: "output", fact: "the largest average as a float" }
      ],
      twist: "Actually, k can be any value from 1 to n, and n can be up to 100,000. How do you keep it efficient?"
    },
    method_name: "find_max_average", arguments: "nums, k", comparison: "float",
    cases: [
      [ [ [ 1, 12, -5, -6, 50, 3 ], 4 ], 12.75 ], [ [ [ 5 ], 1 ], 5.0 ],
      [ [ [ -5, -2, -3 ], 2 ], -2.5 ], [ [ [ 1, 2, 3, 4 ], 2 ], 3.5 ],
      [ [ [ 1, 2, 3, 4 ], 4 ], 2.5 ], [ [ [ -1, -2, -3 ], 1 ], -1.0 ], [ [ [ 1, 0, 0 ], 3 ], 1.0 / 3 ]
    ]
  },
  {
    topic: "Linked List", slug: "reverse-linked-list", title: "Reverse Linked List", number: 206,
    prerequisites: [ "Arrays & Hashing" ],
    description: "Reverse a singly linked list and return its new head. The judge provides ListNode with val and next accessors and converts the input array into nodes for you. Return a ListNode or nil, not an array. Lists have 0 to 5,000 nodes, with values between -5,000 and 5,000.",
    interview: {
      prompt: "Given a singly linked list of integers, return the values in reverse order as an array.",
      details: [
        { key: "input", fact: "a singly linked list with 0 to 5,000 nodes" },
        { key: "values", fact: "between -5,000 and 5,000" },
        { key: "output", fact: "an array of the values reversed" }
      ],
      twist: "Actually, return the new head ListNode instead of an array, reversing the list itself. How would you do that?"
    },
    method_name: "reverse_list", arguments: "head", input_kind: "linked_list",
    cases: [
      [ [ [ 1, 2, 3, 4, 5 ] ], [ 5, 4, 3, 2, 1 ] ], [ [ [ 1, 2 ] ], [ 2, 1 ] ], [ [ [] ], [] ],
      [ [ [ 0 ] ], [ 0 ] ], [ [ [ -1, 0, 1 ] ], [ 1, 0, -1 ] ], [ [ [ 4, 4, 2 ] ], [ 2, 4, 4 ] ]
    ]
  },
  # More Easy practice for each topic. The first problem of a topic above declares its prerequisites.
  {
    topic: "Arrays & Hashing", slug: "valid-anagram", title: "Valid Anagram", number: 242,
    description: "Return true when t uses exactly the same letters as s, each the same number of times, in any order; otherwise return false. Both strings hold 1 to 50,000 lowercase English letters.",
    interview: {
      prompt: "Given two short words, tell me whether one is a rearrangement of the other.",
      details: [
        { key: "alphabet", fact: "lowercase English letters only" },
        { key: "counts", fact: "every letter must appear the same number of times in both words" },
        { key: "output", fact: "return true or false" }
      ],
      twist: "Actually, each string can hold up to 50,000 letters, and I want better than sorting. Can you decide in linear time?"
    },
    method_name: "is_anagram", arguments: "s, t",
    cases: [
      [ [ "anagram", "nagaram" ], true ], [ [ "rat", "car" ], false ], [ [ "a", "a" ], true ],
      [ [ "ab", "a" ], false ], [ [ "aacc", "ccac" ], false ], [ [ "listen", "silent" ], true ]
    ]
  },
  {
    topic: "Arrays & Hashing", slug: "majority-element", title: "Majority Element", number: 169,
    description: "Return the value that fills more than half of the positions in nums. Such a value always exists. The array has 1 to 50,000 integers between -1,000,000,000 and 1,000,000,000.",
    interview: {
      prompt: "Given a short list of numbers, tell me which number shows up the most.",
      details: [
        { key: "guarantee", fact: "one value always fills more than half of the list" },
        { key: "range", fact: "values between -10^9 and 10^9" },
        { key: "output", fact: "return the value itself, not how often it appears" }
      ],
      twist: "Actually, the list can hold up to 50,000 numbers. Does your approach still take only one pass or one sort?"
    },
    method_name: "majority_element", arguments: "nums",
    cases: [
      [ [ [ 3, 2, 3 ] ], 3 ], [ [ [ 2, 2, 1, 1, 1, 2, 2 ] ], 2 ], [ [ [ 1 ] ], 1 ],
      [ [ [ -1, -1, 2 ] ], -1 ], [ [ [ 5, 5, 5, 5 ] ], 5 ], [ [ [ 1, 2, 1, 2, 1 ] ], 1 ]
    ]
  },
  {
    topic: "Arrays & Hashing", slug: "missing-number", title: "Missing Number", number: 268,
    description: "nums holds n distinct integers taken from 0 through n, so exactly one value in that range is absent. Return the absent value. n is between 1 and 10,000.",
    interview: {
      prompt: "Given a few numbers that should count up from 0, tell me which one is missing.",
      details: [
        { key: "range", fact: "n distinct values taken from 0 through n" },
        { key: "order", fact: "the numbers can arrive in any order" },
        { key: "output", fact: "return the one absent value" }
      ],
      twist: "Actually, there can be 10,000 numbers and they are not sorted. Can you find the missing one without sorting?"
    },
    method_name: "missing_number", arguments: "nums",
    cases: [
      [ [ [ 3, 0, 1 ] ], 2 ], [ [ [ 0, 1 ] ], 2 ], [ [ [ 9, 6, 4, 2, 3, 5, 7, 0, 1 ] ], 8 ],
      [ [ [ 0 ] ], 1 ], [ [ [ 1 ] ], 0 ], [ [ [ 1, 2 ] ], 0 ]
    ]
  },
  {
    topic: "Arrays & Hashing", slug: "max-consecutive-ones", title: "Max Consecutive Ones", number: 485,
    description: "nums contains only 0s and 1s. Return the length of the longest run of 1s that sit next to each other. The array has 1 to 100,000 values.",
    interview: {
      prompt: "Given a short list of 0s and 1s, tell me the longest streak of 1s.",
      details: [
        { key: "values", fact: "only 0 and 1" },
        { key: "streak", fact: "the 1s must be next to each other" },
        { key: "output", fact: "return the length of the streak, 0 if there are no 1s" }
      ],
      twist: "Actually, the list can hold 100,000 values. Can you answer in one pass with constant extra space?"
    },
    method_name: "find_max_consecutive_ones", arguments: "nums",
    cases: [
      [ [ [ 1, 1, 0, 1, 1, 1 ] ], 3 ], [ [ [ 1, 0, 1, 1, 0, 1 ] ], 2 ], [ [ [ 0 ] ], 0 ],
      [ [ [ 1 ] ], 1 ], [ [ [ 0, 0, 0 ] ], 0 ], [ [ [ 1, 1, 1, 1 ] ], 4 ]
    ]
  },
  {
    topic: "Two Pointers", slug: "is-subsequence", title: "Is Subsequence", number: 392,
    description: "Return true when s can be formed by deleting zero or more characters from t without reordering the rest; otherwise return false. s has 0 to 100 lowercase letters and t has 0 to 10,000.",
    interview: {
      prompt: "Given two words, tell me whether the letters of the first appear in the second.",
      details: [
        { key: "order", fact: "the letters must appear in the same order, but need not be adjacent" },
        { key: "alphabet", fact: "lowercase English letters only" },
        { key: "output", fact: "return true or false" }
      ],
      twist: "Actually, either string may be empty, and the second can hold 10,000 letters. What does your approach return for an empty first string, and is it still one pass?"
    },
    method_name: "is_subsequence", arguments: "s, t",
    cases: [
      [ [ "abc", "ahbgdc" ], true ], [ [ "axc", "ahbgdc" ], false ], [ [ "", "abc" ], true ],
      [ [ "abc", "" ], false ], [ [ "aaa", "aa" ], false ], [ [ "ace", "abcde" ], true ]
    ]
  },
  {
    topic: "Two Pointers", slug: "minimum-common-value", title: "Minimum Common Value", number: 2540,
    description: "nums1 and nums2 are each sorted in non-decreasing order. Return the smallest integer found in both arrays, or -1 when they share none. Each array has 1 to 100,000 integers between 1 and 1,000,000,000.",
    interview: {
      prompt: "Given two short lists of numbers, tell me the smallest number that is in both.",
      details: [
        { key: "order", fact: "both lists are sorted in non-decreasing order" },
        { key: "absent", fact: "return -1 when they share no number" },
        { key: "duplicates", fact: "a list may repeat a number" }
      ],
      twist: "Actually, each list can hold 100,000 numbers, and I want you to use no extra memory. How do you use the fact that both are sorted?"
    },
    method_name: "get_common", arguments: "nums1, nums2",
    cases: [
      [ [ [ 1, 2, 3 ], [ 2, 4 ] ], 2 ], [ [ [ 1, 2, 3, 6 ], [ 2, 3, 4, 5 ] ], 2 ], [ [ [ 1, 2 ], [ 3, 4 ] ], -1 ],
      [ [ [ 5 ], [ 5 ] ], 5 ], [ [ [ 1, 3, 5, 7 ], [ 2, 4, 6, 7 ] ], 7 ], [ [ [ 1, 1, 2 ], [ 1, 2, 2 ] ], 1 ]
    ]
  },
  {
    topic: "Stack", slug: "maximum-nesting-depth-of-the-parentheses", title: "Maximum Nesting Depth of the Parentheses", number: 1614,
    description: "s is a valid expression made of digits, the operators + - * /, and balanced round brackets. Return the largest number of brackets that are open at the same time. The string has 1 to 100 characters.",
    interview: {
      prompt: "Given a string of balanced round brackets, tell me how deeply they nest.",
      details: [
        { key: "validity", fact: "the brackets are always balanced" },
        { key: "output", fact: "the largest number of brackets open at once, 0 when there are none" },
        { key: "size", fact: "1 to 100 characters" }
      ],
      twist: "Actually, the string is a full arithmetic expression with digits and + - * / mixed in between the brackets. Does your approach change?"
    },
    method_name: "max_depth", arguments: "s",
    cases: [
      [ [ "(1+(2*3)+((8)/4))+1" ], 3 ], [ [ "(1)+((2))+(((3)))" ], 3 ], [ [ "1+2" ], 0 ],
      [ [ "()" ], 1 ], [ [ "(()(()))" ], 3 ], [ [ "()()" ], 1 ]
    ]
  },
  {
    topic: "Stack", slug: "backspace-string-compare", title: "Backspace String Compare", number: 844,
    description: "Type s and t into empty text editors, where # means backspace and does nothing when the text is already empty. Return true when both editors end with the same text. Each string has 1 to 200 lowercase letters and # characters.",
    interview: {
      prompt: "Given two strings typed into a text editor, tell me whether they end up equal.",
      details: [
        { key: "backspace", fact: "the # character deletes the character before it" },
        { key: "alphabet", fact: "lowercase letters and # only" },
        { key: "output", fact: "return true or false" }
      ],
      twist: "Actually, a # can arrive when the text is already empty, and then nothing happens. Does your approach handle that?"
    },
    method_name: "backspace_compare", arguments: "s, t",
    cases: [
      [ [ "ab#c", "ad#c" ], true ], [ [ "ab##", "c#d#" ], true ], [ [ "a#c", "b" ], false ],
      [ [ "#a", "a" ], true ], [ [ "a", "a#" ], false ], [ [ "abc###", "#" ], true ]
    ]
  },
  {
    topic: "Binary Search", slug: "search-insert-position", title: "Search Insert Position", number: 35,
    description: "nums is sorted in increasing order with distinct integers. Return the index of target, or the index where it would be inserted to keep the order. Use O(log n) time. The array has 1 to 10,000 values, with values and target between -10,000 and 10,000.",
    interview: {
      prompt: "Given a short sorted list of distinct integers and a target, tell me where the target belongs.",
      details: [
        { key: "found", fact: "return the target's zero-based index when it is present" },
        { key: "absent", fact: "return the index where it would be inserted to keep the list sorted" },
        { key: "size", fact: "only a handful of values" }
      ],
      twist: "Actually, the list can hold up to 10,000 values, and your solution must run in O(log n) time. Does your approach meet that?"
    },
    method_name: "search_insert", arguments: "nums, target",
    cases: [
      [ [ [ 1, 3, 5, 6 ], 5 ], 2 ], [ [ [ 1, 3, 5, 6 ], 2 ], 1 ], [ [ [ 1, 3, 5, 6 ], 7 ], 4 ],
      [ [ [ 1, 3, 5, 6 ], 0 ], 0 ], [ [ [ 1 ], 1 ], 0 ], [ [ [ 1 ], 2 ], 1 ]
    ]
  },
  {
    topic: "Binary Search", slug: "sqrtx", title: "Sqrt(x)", number: 69,
    description: "Return the square root of the non-negative integer x, rounded down to the nearest integer. Do not use a built-in power or square-root function. x is between 0 and 2,147,483,647.",
    interview: {
      prompt: "Given a small whole number, tell me its square root.",
      details: [
        { key: "rounding", fact: "round down when the root is not a whole number" },
        { key: "input", fact: "a non-negative integer" },
        { key: "tools", fact: "no built-in power or square-root function" }
      ],
      twist: "Actually, x can be as large as 2,147,483,647, so trying every number is too slow. How do you narrow the search?"
    },
    method_name: "my_sqrt", arguments: "x",
    cases: [
      [ [ 4 ], 2 ], [ [ 8 ], 2 ], [ [ 0 ], 0 ], [ [ 1 ], 1 ],
      [ [ 15 ], 3 ], [ [ 2_147_395_599 ], 46_339 ], [ [ 2_147_483_647 ], 46_340 ]
    ]
  },
  {
    topic: "Binary Search", slug: "valid-perfect-square", title: "Valid Perfect Square", number: 367,
    description: "Return true when the positive integer num is the square of a whole number; otherwise return false. Do not use a built-in square-root function. num is between 1 and 2,147,483,647.",
    interview: {
      prompt: "Given a small positive whole number, tell me whether it is a perfect square.",
      details: [
        { key: "input", fact: "a positive integer" },
        { key: "tools", fact: "no built-in square-root function" },
        { key: "output", fact: "return true or false" }
      ],
      twist: "Actually, num can be as large as 2,147,483,647. How do you avoid checking every smaller number?"
    },
    method_name: "is_perfect_square", arguments: "num",
    cases: [
      [ [ 16 ], true ], [ [ 14 ], false ], [ [ 1 ], true ],
      [ [ 2 ], false ], [ [ 2_147_395_600 ], true ], [ [ 2_147_483_647 ], false ]
    ]
  },
  {
    topic: "Sliding Window", slug: "best-time-to-buy-and-sell-stock", title: "Best Time to Buy and Sell Stock", number: 121,
    description: "prices[i] is a stock's price on day i. Buy on one day and sell on a later day to earn the largest profit, and return that profit. Return 0 when no trade makes money. The array has 1 to 100,000 prices between 0 and 10,000.",
    interview: {
      prompt: "Given a week of daily stock prices, tell me the most money I could make.",
      details: [
        { key: "trades", fact: "buy once and sell once" },
        { key: "order", fact: "you must sell on a later day than you buy" },
        { key: "loss", fact: "return 0 when no trade makes a profit" }
      ],
      twist: "Actually, there can be 100,000 days of prices, so comparing every pair of days is too slow. Can you do it in one pass?"
    },
    method_name: "max_profit", arguments: "prices",
    cases: [
      [ [ [ 7, 1, 5, 3, 6, 4 ] ], 5 ], [ [ [ 7, 6, 4, 3, 1 ] ], 0 ], [ [ [ 1 ] ], 0 ],
      [ [ [ 1, 2 ] ], 1 ], [ [ [ 2, 4, 1 ] ], 2 ], [ [ [ 3, 3, 3 ] ], 0 ]
    ]
  },
  {
    topic: "Sliding Window", slug: "contains-duplicate-ii", title: "Contains Duplicate II", number: 219,
    description: "Return true when two different positions i and j hold the same value and are at most k apart, that is, abs(i - j) <= k; otherwise return false. The array has 1 to 100,000 integers between -1,000,000,000 and 1,000,000,000, and 0 <= k <= 100,000.",
    interview: {
      prompt: "Given a short list of numbers, tell me whether any number repeats.",
      details: [
        { key: "output", fact: "return true or false" },
        { key: "range", fact: "values between -10^9 and 10^9" },
        { key: "size", fact: "1 to 100,000 numbers" }
      ],
      twist: "Actually, a repeat only counts when the two equal numbers are at most k positions apart. How do you track just the last k numbers?"
    },
    method_name: "contains_nearby_duplicate", arguments: "nums, k",
    cases: [
      [ [ [ 1, 2, 3, 1 ], 3 ], true ], [ [ [ 1, 0, 1, 1 ], 1 ], true ], [ [ [ 1, 2, 3, 1, 2, 3 ], 2 ], false ],
      [ [ [ 1 ], 0 ], false ], [ [ [ 1, 1 ], 0 ], false ], [ [ [ 1, 2, 1 ], 1 ], false ]
    ]
  },
  {
    topic: "Linked List", slug: "middle-of-the-linked-list", title: "Middle of the Linked List", number: 876,
    description: "Return the middle node of a singly linked list. When the list has two middle nodes, return the second one. The judge provides ListNode and shows the returned node together with every node after it. Lists have 1 to 100 nodes, with values between 1 and 100.",
    interview: {
      prompt: "Given a singly linked list with an odd number of nodes, give me the middle value.",
      details: [
        { key: "input", fact: "a singly linked list with 1 to 100 nodes" },
        { key: "length", fact: "the length is not given; you can only walk the list" },
        { key: "output", fact: "the value of the middle node" }
      ],
      twist: "Actually, return the middle ListNode itself, and the list may have an even number of nodes, in which case return the second of the two middle nodes. Can you do it in one walk?"
    },
    method_name: "middle_node", arguments: "head", input_kind: "linked_list",
    cases: [
      [ [ [ 1, 2, 3, 4, 5 ] ], [ 3, 4, 5 ] ], [ [ [ 1, 2, 3, 4, 5, 6 ] ], [ 4, 5, 6 ] ], [ [ [ 1 ] ], [ 1 ] ],
      [ [ [ 1, 2 ] ], [ 2 ] ], [ [ [ 7, 8, 9 ] ], [ 8, 9 ] ], [ [ [ 4, 4, 4, 4 ] ], [ 4, 4 ] ]
    ]
  },
  {
    topic: "Linked List", slug: "remove-duplicates-from-sorted-list", title: "Remove Duplicates from Sorted List", number: 83,
    description: "The linked list is sorted in non-decreasing order. Delete nodes so that every value appears once, keep the list sorted, and return its head. Return a ListNode or nil, not an array. Lists have 0 to 300 nodes, with values between -100 and 100.",
    interview: {
      prompt: "Given a sorted singly linked list of integers, give me its distinct values as an array.",
      details: [
        { key: "order", fact: "sorted in non-decreasing order, so equal values are adjacent" },
        { key: "size", fact: "0 to 300 nodes" },
        { key: "output", fact: "an array of the distinct values in order" }
      ],
      twist: "Actually, change the list itself: unlink the repeated nodes and return the head ListNode instead of an array. How would you do that?"
    },
    method_name: "delete_duplicates", arguments: "head", input_kind: "linked_list",
    cases: [
      [ [ [ 1, 1, 2 ] ], [ 1, 2 ] ], [ [ [ 1, 1, 2, 3, 3 ] ], [ 1, 2, 3 ] ], [ [ [] ], [] ],
      [ [ [ 1 ] ], [ 1 ] ], [ [ [ 2, 2, 2 ] ], [ 2 ] ], [ [ [ -1, 0, 0, 1 ] ], [ -1, 0, 1 ] ]
    ]
  },
  {
    topic: "Linked List", slug: "remove-linked-list-elements", title: "Remove Linked List Elements", number: 203,
    description: "Delete every node whose value equals val and return the head of the remaining list. Return a ListNode or nil, not an array. Lists have 0 to 10,000 nodes, with node values between 1 and 50 and val between 0 and 50.",
    interview: {
      prompt: "Given a singly linked list of integers and a value, give me the list's values without that value, as an array.",
      details: [
        { key: "matches", fact: "the value can appear many times, or not at all" },
        { key: "size", fact: "0 to 10,000 nodes" },
        { key: "output", fact: "an array of the remaining values in order" }
      ],
      twist: "Actually, change the list itself and return the head ListNode. The head may be one of the nodes to delete, and every node may match. How do you handle that?"
    },
    method_name: "remove_elements", arguments: "head, val", input_kind: "linked_list",
    cases: [
      [ [ [ 1, 2, 6, 3, 4, 5, 6 ], 6 ], [ 1, 2, 3, 4, 5 ] ], [ [ [ 7, 7, 7, 7 ], 7 ], [] ], [ [ [], 1 ], [] ],
      [ [ [ 1, 2, 3 ], 4 ], [ 1, 2, 3 ] ], [ [ [ 1, 2, 1 ], 1 ], [ 2 ] ], [ [ [ 5 ], 5 ], [] ]
    ]
  },
  # Topics beyond the original six. Each one opens after Arrays & Hashing.
  {
    topic: "Dynamic Programming", slug: "climbing-stairs", title: "Climbing Stairs", number: 70,
    prerequisites: [ "Arrays & Hashing" ],
    description: "A staircase has n steps, and each move climbs 1 or 2 steps. Return the number of different ways to reach the top. n is between 1 and 45.",
    interview: {
      prompt: "I climb a short staircase one or two steps at a time. Tell me how many ways I can reach the top.",
      details: [
        { key: "moves", fact: "each move climbs exactly 1 or 2 steps" },
        { key: "order", fact: "the order of moves matters, so 1 then 2 differs from 2 then 1" },
        { key: "size", fact: "only a handful of steps" }
      ],
      twist: "Actually, the staircase can have 45 steps, so trying every sequence of moves is far too slow. How do you reuse the answers for smaller staircases?"
    },
    method_name: "climb_stairs", arguments: "n",
    cases: [
      [ [ 2 ], 2 ], [ [ 3 ], 3 ], [ [ 1 ], 1 ],
      [ [ 5 ], 8 ], [ [ 10 ], 89 ], [ [ 45 ], 1_836_311_903 ]
    ]
  },
  {
    topic: "Dynamic Programming", slug: "fibonacci-number", title: "Fibonacci Number", number: 509,
    description: "The Fibonacci numbers start with F(0) = 0 and F(1) = 1, and every later one is the sum of the two before it. Return F(n). n is between 0 and 30.",
    interview: {
      prompt: "Give me the n-th Fibonacci number for a small n.",
      details: [
        { key: "start", fact: "F(0) = 0 and F(1) = 1" },
        { key: "rule", fact: "each later number is the sum of the two before it" },
        { key: "size", fact: "n is small, below 10" }
      ],
      twist: "Actually, n can be 30, and plain recursion recomputes the same values over a million times. How do you compute each value only once?"
    },
    method_name: "fib", arguments: "n",
    cases: [
      [ [ 2 ], 1 ], [ [ 3 ], 2 ], [ [ 0 ], 0 ],
      [ [ 1 ], 1 ], [ [ 10 ], 55 ], [ [ 30 ], 832_040 ]
    ]
  },
  {
    topic: "Dynamic Programming", slug: "min-cost-climbing-stairs", title: "Min Cost Climbing Stairs", number: 746,
    description: "cost[i] is the price of standing on step i. After paying for a step you climb 1 or 2 steps. You may start on step 0 or step 1, and the top is one past the last step. Return the smallest total price to reach the top. The array has 2 to 1,000 prices between 0 and 999.",
    interview: {
      prompt: "Each stair has a price to stand on, and I climb one or two stairs at a time. Tell me the cheapest way to the top.",
      details: [
        { key: "start", fact: "you may start on step 0 or step 1" },
        { key: "top", fact: "the top is one past the last step, and it costs nothing" },
        { key: "payment", fact: "you pay a step's price when you leave it" }
      ],
      twist: "Actually, there can be 1,000 steps, so trying every path is too slow. What is the cheapest way to reach step i in terms of the steps below it?"
    },
    method_name: "min_cost_climbing_stairs", arguments: "cost",
    cases: [
      [ [ [ 10, 15, 20 ] ], 15 ], [ [ [ 1, 100, 1, 1, 1, 100, 1, 1, 100, 1 ] ], 6 ], [ [ [ 0, 0 ] ], 0 ],
      [ [ [ 5, 3 ] ], 3 ], [ [ [ 1, 2, 3 ] ], 2 ], [ [ [ 10, 1, 10, 1 ] ], 2 ]
    ]
  },
  {
    topic: "Dynamic Programming", slug: "n-th-tribonacci-number", title: "N-th Tribonacci Number", number: 1137,
    description: "The Tribonacci numbers start with T(0) = 0, T(1) = 1, and T(2) = 1, and every later one is the sum of the three before it. Return T(n). n is between 0 and 37.",
    interview: {
      prompt: "There is a sequence like Fibonacci that adds the previous three numbers. Give me its n-th number for a small n.",
      details: [
        { key: "start", fact: "T(0) = 0, T(1) = 1, T(2) = 1" },
        { key: "rule", fact: "each later number is the sum of the three before it" },
        { key: "size", fact: "n is small, below 10" }
      ],
      twist: "Actually, n can be 37, where plain recursion makes billions of calls. How do you keep only what you need?"
    },
    method_name: "tribonacci", arguments: "n",
    cases: [
      [ [ 4 ], 4 ], [ [ 25 ], 1_389_537 ], [ [ 0 ], 0 ], [ [ 1 ], 1 ],
      [ [ 2 ], 1 ], [ [ 3 ], 2 ], [ [ 37 ], 2_082_876_103 ]
    ]
  },
  {
    topic: "Math & Bit Manipulation", slug: "palindrome-number", title: "Palindrome Number", number: 9,
    prerequisites: [ "Arrays & Hashing" ],
    description: "Return true when the integer x reads the same from left to right and from right to left; otherwise return false. A negative number is never a palindrome because of its minus sign. x is between -2,147,483,648 and 2,147,483,647.",
    interview: {
      prompt: "Given a positive whole number, tell me whether it reads the same forwards and backwards.",
      details: [
        { key: "input", fact: "a whole number, positive at first" },
        { key: "output", fact: "return true or false" },
        { key: "single", fact: "a single digit is a palindrome" }
      ],
      twist: "Actually, x can be negative, and the minus sign counts, so -121 is not a palindrome. Can you also decide without turning the number into a string?"
    },
    method_name: "is_palindrome", arguments: "x",
    cases: [
      [ [ 121 ], true ], [ [ -121 ], false ], [ [ 10 ], false ], [ [ 0 ], true ],
      [ [ 7 ], true ], [ [ 1221 ], true ], [ [ 123 ], false ]
    ]
  },
  {
    topic: "Math & Bit Manipulation", slug: "power-of-two", title: "Power of Two", number: 231,
    description: "Return true when n equals 2 raised to some whole-number power, such as 1, 2, 4, or 8; otherwise return false. n is between -2,147,483,648 and 2,147,483,647.",
    interview: {
      prompt: "Given a positive whole number, tell me whether it is a power of two.",
      details: [
        { key: "one", fact: "1 counts, because it is 2 to the power 0" },
        { key: "output", fact: "return true or false" },
        { key: "input", fact: "a whole number, positive at first" }
      ],
      twist: "Actually, n can be zero or negative, and neither is a power of two. Can you decide without a loop, using the bits of n?"
    },
    method_name: "is_power_of_two", arguments: "n",
    cases: [
      [ [ 1 ], true ], [ [ 16 ], true ], [ [ 3 ], false ], [ [ 0 ], false ],
      [ [ -8 ], false ], [ [ 1_073_741_824 ], true ], [ [ 6 ], false ]
    ]
  },
  {
    topic: "Math & Bit Manipulation", slug: "number-of-1-bits", title: "Number of 1 Bits", number: 191,
    description: "Return how many 1 bits appear in the binary form of the positive integer n. n is between 1 and 2,147,483,647.",
    interview: {
      prompt: "Given a small positive number, tell me how many 1s are in its binary form.",
      details: [
        { key: "input", fact: "a positive integer" },
        { key: "output", fact: "the count of 1 bits" },
        { key: "example", fact: "11 is 1011 in binary, so the answer is 3" }
      ],
      twist: "Actually, n can be as large as 2,147,483,647. Can you count without building a binary string, looking at one bit at a time?"
    },
    method_name: "hamming_weight", arguments: "n",
    cases: [
      [ [ 11 ], 3 ], [ [ 128 ], 1 ], [ [ 2_147_483_645 ], 30 ],
      [ [ 1 ], 1 ], [ [ 255 ], 8 ], [ [ 1024 ], 1 ]
    ]
  },
  {
    topic: "Math & Bit Manipulation", slug: "single-number", title: "Single Number", number: 136,
    description: "Every value in nums appears exactly twice except for one value that appears once. Return that value. The array has 1 to 30,000 integers between -30,000 and 30,000.",
    interview: {
      prompt: "Given a short list where every number has a twin except one, tell me the one without a twin.",
      details: [
        { key: "pairs", fact: "every other value appears exactly twice" },
        { key: "order", fact: "the twins need not be next to each other" },
        { key: "range", fact: "values between -30,000 and 30,000" }
      ],
      twist: "Actually, the list can hold 30,000 numbers and I want constant extra memory, so no hash. What happens when you XOR a number with itself?"
    },
    method_name: "single_number", arguments: "nums",
    cases: [
      [ [ [ 2, 2, 1 ] ], 1 ], [ [ [ 4, 1, 2, 1, 2 ] ], 4 ], [ [ [ 1 ] ], 1 ],
      [ [ [ -3, 7, 7 ] ], -3 ], [ [ [ 0, 5, 0 ] ], 5 ], [ [ [ 9, 8, 9 ] ], 8 ]
    ]
  },
  {
    topic: "Greedy", slug: "assign-cookies", title: "Assign Cookies", number: 455,
    prerequisites: [ "Arrays & Hashing" ],
    description: "g[i] is the smallest cookie size that makes child i content, and s[j] is the size of cookie j. Each child gets at most one cookie and each cookie goes to at most one child. Return the largest number of content children. g has 1 to 30,000 values, s has 0 to 30,000, and every size is at least 1.",
    interview: {
      prompt: "I have some cookies and some children, and each child wants a cookie of at least a certain size. Tell me how many children I can make happy.",
      details: [
        { key: "sharing", fact: "each child gets at most one cookie, and a cookie cannot be split" },
        { key: "content", fact: "a child is content when the cookie is at least as big as the child wants" },
        { key: "order", fact: "neither list is sorted" }
      ],
      twist: "Actually, there can be 30,000 children and 30,000 cookies, and there may be no cookies at all. Which child should get the smallest cookie that fits?"
    },
    method_name: "find_content_children", arguments: "g, s",
    cases: [
      [ [ [ 1, 2, 3 ], [ 1, 1 ] ], 1 ], [ [ [ 1, 2 ], [ 1, 2, 3 ] ], 2 ], [ [ [ 5 ], [] ], 0 ],
      [ [ [ 1, 1 ], [ 2 ] ], 1 ], [ [ [ 10, 9, 8, 7 ], [ 5, 6, 7, 8 ] ], 2 ], [ [ [ 2, 3 ], [ 1 ] ], 0 ]
    ]
  },
  {
    topic: "Greedy", slug: "lemonade-change", title: "Lemonade Change", number: 860,
    description: "Each lemonade costs 5. Customers pay in order with a 5, 10, or 20 bill, and you start with no money. Return true when you can give every customer correct change; otherwise return false. bills has 1 to 100,000 values.",
    interview: {
      prompt: "I sell lemonade for 5 dollars and customers pay one at a time. Tell me whether I can always give change.",
      details: [
        { key: "bills", fact: "customers pay with a 5, 10, or 20 bill" },
        { key: "start", fact: "you start with no change at all" },
        { key: "order", fact: "customers are served in the given order" }
      ],
      twist: "Actually, there can be 100,000 customers. When someone pays with a 20, you can give 10 + 5 or three 5s. Which should you prefer, and why?"
    },
    method_name: "lemonade_change", arguments: "bills",
    cases: [
      [ [ [ 5, 5, 5, 10, 20 ] ], true ], [ [ [ 5, 5, 10, 10, 20 ] ], false ], [ [ [ 5 ] ], true ],
      [ [ [ 10 ] ], false ], [ [ [ 5, 10, 5, 20 ] ], true ], [ [ [ 5, 5, 5, 20 ] ], true ], [ [ [ 5, 20 ] ], false ]
    ]
  },
  {
    topic: "Greedy", slug: "can-place-flowers", title: "Can Place Flowers", number: 605,
    description: "flowerbed is a row of plots, where 1 is planted and 0 is empty, and no two planted plots are next to each other. Return true when n more flowers can be planted without putting two flowers side by side; otherwise return false. The row has 1 to 20,000 plots, and n is between 0 and 20,000.",
    interview: {
      prompt: "I have a row of garden plots, some already planted. Tell me whether I can plant one more flower.",
      details: [
        { key: "rule", fact: "two flowers can never be in neighbouring plots" },
        { key: "input", fact: "1 means planted, 0 means empty, and the row already follows the rule" },
        { key: "edges", fact: "the first and last plots have only one neighbour" }
      ],
      twist: "Actually, I want to plant n flowers, not just one, and the row can have 20,000 plots. Can you decide in a single pass?"
    },
    method_name: "can_place_flowers", arguments: "flowerbed, n",
    cases: [
      [ [ [ 1, 0, 0, 0, 1 ], 1 ], true ], [ [ [ 1, 0, 0, 0, 1 ], 2 ], false ], [ [ [ 0 ], 1 ], true ],
      [ [ [ 1 ], 0 ], true ], [ [ [ 0, 0, 1 ], 1 ], true ], [ [ [ 1, 0, 1 ], 1 ], false ], [ [ [ 0, 0, 0, 0, 0 ], 3 ], true ]
    ]
  },
  {
    topic: "Greedy", slug: "longest-palindrome", title: "Longest Palindrome", number: 409,
    description: "Return the length of the longest palindrome that can be built from the letters of s, using each letter at most as often as it appears. Uppercase and lowercase letters are different. s has 1 to 2,000 English letters.",
    interview: {
      prompt: "Given a handful of lowercase letter tiles, tell me the longest palindrome I can build with them.",
      details: [
        { key: "output", fact: "return the length, not the palindrome itself" },
        { key: "tiles", fact: "you may rearrange the letters and leave some unused" },
        { key: "middle", fact: "one letter may sit alone in the middle" }
      ],
      twist: "Actually, the letters can be uppercase or lowercase, and A is a different letter from a. Does your counting still work?"
    },
    method_name: "longest_palindrome", arguments: "s",
    cases: [
      [ [ "abccccdd" ], 7 ], [ [ "a" ], 1 ], [ [ "Aa" ], 1 ],
      [ [ "bb" ], 2 ], [ [ "abc" ], 1 ], [ [ "aaabbb" ], 5 ], [ [ "ccc" ], 3 ]
    ]
  }
].freeze
