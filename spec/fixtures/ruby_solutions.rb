module RubySolutions
  CORRECT = {
    "contains-duplicate" => <<~RUBY,
      def contains_duplicate(nums)
        Set.new(nums).length != nums.length
      end
    RUBY
    "valid-palindrome" => <<~RUBY,
      def is_palindrome(s)
        letters = s.downcase.gsub(/[^a-z0-9]/, "")
        letters == letters.reverse
      end
    RUBY
    "valid-parentheses" => <<~RUBY,
      def is_valid(s)
        stack = []
        pairs = { ")" => "(", "]" => "[", "}" => "{" }
        s.each_char do |char|
          if pairs.key?(char)
            return false unless stack.pop == pairs[char]
          else
            stack << char
          end
        end
        stack.empty?
      end
    RUBY
    "binary-search" => <<~RUBY,
      def search(nums, target)
        left = 0
        right = nums.length - 1
        while left <= right
          middle = (left + right) / 2
          return middle if nums[middle] == target
          if nums[middle] < target
            left = middle + 1
          else
            right = middle - 1
          end
        end
        -1
      end
    RUBY
    "maximum-average-subarray-i" => <<~RUBY,
      def find_max_average(nums, k)
        total = nums.first(k).sum
        best = total
        (k...nums.length).each do |index|
          total += nums[index] - nums[index - k]
          best = [best, total].max
        end
        best.to_f / k
      end
    RUBY
    "reverse-linked-list" => <<~RUBY,
      def reverse_list(head)
        previous = nil
        while head
          following = head.next
          head.next = previous
          previous = head
          head = following
        end
        previous
      end
    RUBY
    "valid-anagram" => <<~RUBY,
      def is_anagram(s, t)
        s.chars.tally == t.chars.tally
      end
    RUBY
    "majority-element" => <<~RUBY,
      def majority_element(nums)
        nums.tally.max_by { |_value, count| count }.first
      end
    RUBY
    "missing-number" => <<~RUBY,
      def missing_number(nums)
        nums.length * (nums.length + 1) / 2 - nums.sum
      end
    RUBY
    "max-consecutive-ones" => <<~RUBY,
      def find_max_consecutive_ones(nums)
        best = 0
        run = 0
        nums.each do |value|
          run = value == 1 ? run + 1 : 0
          best = run if run > best
        end
        best
      end
    RUBY
    "is-subsequence" => <<~RUBY,
      def is_subsequence(s, t)
        matched = 0
        t.each_char { |char| matched += 1 if matched < s.length && s[matched] == char }
        matched == s.length
      end
    RUBY
    "minimum-common-value" => <<~RUBY,
      def get_common(nums1, nums2)
        first = 0
        second = 0
        while first < nums1.length && second < nums2.length
          return nums1[first] if nums1[first] == nums2[second]
          if nums1[first] < nums2[second]
            first += 1
          else
            second += 1
          end
        end
        -1
      end
    RUBY
    "maximum-nesting-depth-of-the-parentheses" => <<~RUBY,
      def max_depth(s)
        best = 0
        depth = 0
        s.each_char do |char|
          depth += 1 if char == "("
          depth -= 1 if char == ")"
          best = depth if depth > best
        end
        best
      end
    RUBY
    "backspace-string-compare" => <<~RUBY,
      def backspace_compare(s, t)
        typed = lambda do |text|
          text.each_char.with_object([]) { |char, stack| char == "#" ? stack.pop : stack.push(char) }
        end
        typed.call(s) == typed.call(t)
      end
    RUBY
    "search-insert-position" => <<~RUBY,
      def search_insert(nums, target)
        left = 0
        right = nums.length
        while left < right
          middle = (left + right) / 2
          if nums[middle] < target
            left = middle + 1
          else
            right = middle
          end
        end
        left
      end
    RUBY
    "sqrtx" => <<~RUBY,
      def my_sqrt(x)
        left = 0
        right = x
        while left < right
          middle = (left + right + 1) / 2
          if middle * middle <= x
            left = middle
          else
            right = middle - 1
          end
        end
        left
      end
    RUBY
    "valid-perfect-square" => <<~RUBY,
      def is_perfect_square(num)
        left = 1
        right = num
        while left <= right
          middle = (left + right) / 2
          square = middle * middle
          return true if square == num
          if square < num
            left = middle + 1
          else
            right = middle - 1
          end
        end
        false
      end
    RUBY
    "best-time-to-buy-and-sell-stock" => <<~RUBY,
      def max_profit(prices)
        lowest = prices.first
        best = 0
        prices.each do |price|
          lowest = price if price < lowest
          best = price - lowest if price - lowest > best
        end
        best
      end
    RUBY
    "contains-duplicate-ii" => <<~RUBY,
      def contains_nearby_duplicate(nums, k)
        last_seen = {}
        nums.each_with_index do |value, index|
          return true if last_seen.key?(value) && index - last_seen[value] <= k
          last_seen[value] = index
        end
        false
      end
    RUBY
    "middle-of-the-linked-list" => <<~RUBY,
      def middle_node(head)
        slow = head
        fast = head
        while fast && fast.next
          slow = slow.next
          fast = fast.next.next
        end
        slow
      end
    RUBY
    "remove-duplicates-from-sorted-list" => <<~RUBY,
      def delete_duplicates(head)
        node = head
        while node && node.next
          if node.next.val == node.val
            node.next = node.next.next
          else
            node = node.next
          end
        end
        head
      end
    RUBY
    "remove-linked-list-elements" => <<~RUBY,
      def remove_elements(head, val)
        head = head.next while head && head.val == val
        node = head
        while node && node.next
          if node.next.val == val
            node.next = node.next.next
          else
            node = node.next
          end
        end
        head
      end
    RUBY
    "climbing-stairs" => <<~RUBY,
      def climb_stairs(n)
        previous = 1
        current = 1
        (n - 1).times { previous, current = current, previous + current }
        current
      end
    RUBY
    "fibonacci-number" => <<~RUBY,
      def fib(n)
        previous = 0
        current = 1
        n.times { previous, current = current, previous + current }
        previous
      end
    RUBY
    "min-cost-climbing-stairs" => <<~RUBY,
      def min_cost_climbing_stairs(cost)
        two_below = 0
        one_below = 0
        (2..cost.length).each do |step|
          two_below, one_below = one_below, [ one_below + cost[step - 1], two_below + cost[step - 2] ].min
        end
        one_below
      end
    RUBY
    "n-th-tribonacci-number" => <<~RUBY,
      def tribonacci(n)
        values = [ 0, 1, 1 ]
        (3..n).each { values << values.last(3).sum }
        values[n]
      end
    RUBY
    "palindrome-number" => <<~RUBY,
      def is_palindrome(x)
        return false if x.negative?

        reversed = 0
        rest = x
        while rest.positive?
          reversed = reversed * 10 + rest % 10
          rest /= 10
        end
        reversed == x
      end
    RUBY
    "power-of-two" => <<~RUBY,
      def is_power_of_two(n)
        n.positive? && (n & (n - 1)).zero?
      end
    RUBY
    "number-of-1-bits" => <<~RUBY,
      def hamming_weight(n)
        count = 0
        while n.positive?
          count += n & 1
          n >>= 1
        end
        count
      end
    RUBY
    "single-number" => <<~RUBY,
      def single_number(nums)
        nums.reduce(0) { |seen, value| seen ^ value }
      end
    RUBY
    "assign-cookies" => <<~RUBY,
      def find_content_children(g, s)
        children = g.sort
        content = 0
        s.sort.each do |cookie|
          content += 1 if content < children.length && cookie >= children[content]
        end
        content
      end
    RUBY
    "lemonade-change" => <<~RUBY,
      def lemonade_change(bills)
        fives = 0
        tens = 0
        bills.each do |bill|
          case bill
          when 5 then fives += 1
          when 10
            fives -= 1
            tens += 1
          else
            if tens.positive?
              tens -= 1
              fives -= 1
            else
              fives -= 3
            end
          end
          return false if fives.negative?
        end
        true
      end
    RUBY
    "can-place-flowers" => <<~RUBY,
      def can_place_flowers(flowerbed, n)
        plots = flowerbed.dup
        plots.each_index do |index|
          next unless plots[index].zero?
          next if index.positive? && plots[index - 1] == 1
          next if index < plots.length - 1 && plots[index + 1] == 1

          plots[index] = 1
          n -= 1
        end
        n <= 0
      end
    RUBY
    "longest-palindrome" => <<~RUBY
      def longest_palindrome(s)
        counts = s.chars.tally.values
        pairs = counts.sum { |count| count / 2 * 2 }
        counts.any?(&:odd?) ? pairs + 1 : pairs
      end
    RUBY
  }.freeze
end
