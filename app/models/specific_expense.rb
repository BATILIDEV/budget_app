class SpecificExpense < ApplicationRecord
  belongs_to :monthly_budget

  validates :name, presence: true, length: { minimum: 2, maximum: 100 }
  validates :amount, presence: true, numericality: { greater_than: 0 }
  validates :category, presence: true
  validates :date, presence: true

  # Scope
  scope :ordered_by_date, -> { order(date: :desc) }
end
