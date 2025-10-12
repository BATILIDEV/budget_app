class CreateSpecificExpenses < ActiveRecord::Migration[8.0]
  def change
    create_table :specific_expenses do |t|
      t.references :monthly_budget, null: false, foreign_key: true
      t.string :name
      t.decimal :amount
      t.string :category
      t.text :description
      t.date :date

      t.timestamps
    end
  end
end
