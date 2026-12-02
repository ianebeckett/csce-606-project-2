class AddCoachPersonaToUsers < ActiveRecord::Migration[8.1]
  def change
    add_column :users, :coach_persona, :string, null: false, default: "senior_swe"
  end
end
