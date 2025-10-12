class CreateIncomes < ActiveRecord::Migration[8.0]
  def change
    create_table :incomes do |t|
      t.references :monthly_budget, null: false, foreign_key: true
      t.string :name
      t.decimal :amount
      t.text :description
      t.date :date

      t.timestamps
    end
  end
end
