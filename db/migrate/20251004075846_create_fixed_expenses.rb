class CreateFixedExpenses < ActiveRecord::Migration[8.0]
  def change
    create_table :fixed_expenses do |t|
      t.string :name
      t.decimal :amount
      t.string :category
      t.text :description

      t.timestamps
    end
  end
end
