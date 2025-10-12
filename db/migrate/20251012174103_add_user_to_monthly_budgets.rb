class AddUserToMonthlyBudgets < ActiveRecord::Migration[8.0]
  def change
    add_reference :monthly_budgets, :user, null: false, foreign_key: true
  end
end
