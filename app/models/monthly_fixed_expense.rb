class MonthlyFixedExpense < ApplicationRecord
  belongs_to :monthly_budget
  belongs_to :category

  validates :name, presence: true, length: { minimum: 2, maximum: 100 }
  validates :amount, presence: true, numericality: { greater_than: 0 }
  validates :category_id, presence: true
end
