class AddCategoryToFixedExpenses < ActiveRecord::Migration[8.0]
  def change
    add_reference :fixed_expenses, :category, null: true, foreign_key: true
  end
end
