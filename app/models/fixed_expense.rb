class FixedExpense < ApplicationRecord
  belongs_to :user
  belongs_to :category

  # Validations
  validates :name, presence: true, length: { minimum: 2, maximum: 100 }
  validates :amount, presence: true, numericality: { greater_than: 0 }
  validates :category_id, presence: true

  # Méthode pour formater le montant (optionnel, pour la console)
  def formatted_amount
    "#{amount} €"
  end
end
