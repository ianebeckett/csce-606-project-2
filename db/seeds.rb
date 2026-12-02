require_relative "judge_problems"

ActiveRecord::Base.transaction do
  # Topics keep the order in which they first appear; a topic may hold several problems.
  topic_names = JUDGE_PROBLEMS.map { |definition| definition.fetch(:topic) }.uniq
  JUDGE_PROBLEMS.each do |definition|
    topic = Topic.find_or_initialize_by(name: definition.fetch(:topic))
    topic.update!(position: topic_names.index(topic.name))
    problem = Problem.find_or_initialize_by(slug: definition.fetch(:slug))
    interview = definition[:interview]
    problem.update!(
      topic: topic, title: definition.fetch(:title), description: definition.fetch(:description),
      difficulty: Problem::EASY, source_url: format(Problem::SOURCE_URL_FORMAT, definition.fetch(:slug)),
      method_name: definition.fetch(:method_name), input_kind: definition.fetch(:input_kind, Problem::ARGUMENTS_INPUT),
      comparison: definition.fetch(:comparison, Problem::EXACT_COMPARISON),
      starter_code: "def #{definition.fetch(:method_name)}(#{definition.fetch(:arguments)})\nend\n",
      interview_prompt: interview&.fetch(:prompt),
      interview_details: interview&.fetch(:details)&.map { |detail| detail.stringify_keys },
      interview_twist: interview&.fetch(:twist)
    )
    definition.fetch(:cases).each_with_index do |(arguments, output), position|
      test_case = problem.test_cases.find_or_initialize_by(position: position)
      test_case.update!(input: { args: arguments }, expected_output: output, visible: position < TestCase::VISIBLE_CASE_COUNT)
    end
  end

  JUDGE_PROBLEMS.each do |definition|
    topic = Topic.find_by!(name: definition.fetch(:topic))
    definition.fetch(:prerequisites, []).each do |name|
      topic.topic_prerequisites.find_or_create_by!(prerequisite_topic: Topic.find_by!(name: name))
    end
  end
end
