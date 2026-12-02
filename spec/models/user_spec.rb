require "rails_helper"

RSpec.describe User do
  describe "#change_coach!" do
    before { seed_judge }
    let(:user) { create_user }

    it "starts with Senior SWE" do
      expect(user.coach_name).to eq("Senior SWE")
    end

    it "switches today's sessions and later ones to the chosen coach" do
      today = user.practice_sessions.for_today(Problem.first)

      user.change_coach!("senior_grug")

      expect(user.reload.coach_name).to eq("Senior Grug")
      expect(today.reload.coach_name).to eq("Senior Grug")
      expect(user.practice_sessions.for_today(Problem.second).coach_persona).to eq("senior_grug")
    end

    it "leaves earlier days and other members alone" do
      earlier = user.practice_sessions.create!(problem: Problem.first, started_at: 2.days.ago)
      other = create_user(email: "other@example.com").practice_sessions.for_today(Problem.first)

      user.change_coach!("senior_grug")

      expect(earlier.reload.coach_persona).to eq("senior_swe")
      expect(other.reload.coach_persona).to eq("senior_swe")
    end

    it "refuses an unknown coach and keeps the current one" do
      expect { user.change_coach!("pirate") }.to raise_error(ActiveRecord::RecordInvalid)
      expect(user.reload.coach_persona).to eq("senior_swe")
    end
  end

  describe "#change_role!" do
    let(:user) { create_user }

    it "switches the member to the requested plan" do
      user.change_role!("Premium")

      expect(user.reload).to be_premium
    end

    it "refuses an unknown plan and keeps the current one" do
      expect { user.change_role!("Bogus") }.to raise_error(ActiveRecord::RecordInvalid)
      expect(user.reload.role).to eq("Free")
    end
  end
end
