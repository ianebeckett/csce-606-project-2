class AddCompilerDiagnosticsToAttempts < ActiveRecord::Migration[8.1]
  def change
    add_column :attempts, :compiler_diagnostics, :jsonb
  end
end
