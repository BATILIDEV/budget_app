class User < ApplicationRecord
  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable

  # Relations
  has_many :monthly_budgets, dependent: :destroy
  has_many :fixed_expenses, dependent: :destroy
  has_many :categories, dependent: :destroy
end
