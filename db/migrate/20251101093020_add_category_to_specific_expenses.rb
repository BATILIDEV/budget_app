class AddCategoryToSpecificExpenses < ActiveRecord::Migration[8.0]
  def change
    add_reference :specific_expenses, :category, null: true, foreign_key: true
  end
end
