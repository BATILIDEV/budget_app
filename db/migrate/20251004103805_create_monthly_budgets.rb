class CreateMonthlyBudgets < ActiveRecord::Migration[8.0]
  def change
    create_table :monthly_budgets do |t|
      t.integer :month
      t.integer :year
      t.string :name

      t.timestamps
    end
      add_index :monthly_budgets, [ :year, :month ], unique: true
  end
end
