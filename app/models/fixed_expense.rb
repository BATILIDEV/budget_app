class FixedExpense < ApplicationRecord
  belongs_to :user

  # Validations
  validates :name, presence: true, length: { minimum: 2, maximum: 100 }
  validates :amount, presence: true, numericality: { greater_than: 0 }
  validates :category, presence: true, inclusion: {
    in: %w[Logement Factures Assurance Transport Abonnements Alimentation Autre],
    message: "%{value} n'est pas une catégorie valide"
  }

  # Méthode pour formater le montant (optionnel, pour la console)
  def formatted_amount
    "#{amount} €"
  end
end
