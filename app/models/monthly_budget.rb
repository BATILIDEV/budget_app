class MonthlyBudget < ApplicationRecord
  belongs_to :user

  # Relations
  has_many :monthly_fixed_expenses, dependent: :destroy
  has_many :specific_expenses, dependent: :destroy
  has_many :incomes, dependent: :destroy

  # Validations
  validates :month, presence: true,
            numericality: { only_integer: true, greater_than_or_equal_to: 1, less_than_or_equal_to: 12 }
  validates :year, presence: true,
            numericality: { only_integer: true, greater_than_or_equal_to: 2000 }
  validates :year, uniqueness: { scope: :month, message: "Un budget existe déjà pour ce mois" }

  # Callback : génère automatiquement le nom si vide
  before_validation :set_default_name, if: -> { name.blank? }

  # Callback : copie les dépenses fixes à la création
  after_create :copy_fixed_expenses

  # Méthodes de calcul
  def total_fixed_expenses
    monthly_fixed_expenses.sum(:amount)
  end

  def total_specific_expenses
    specific_expenses.sum(:amount)
  end

  def total_expenses
    total_fixed_expenses + total_specific_expenses
  end

  def total_incomes
    incomes.sum(:amount)
  end

  def balance
    total_incomes - total_expenses
  end

  def formatted_month_year
    "#{month_name} #{year}"
  end

  def month_name
    Date::MONTHNAMES[month]
  end

  def expenses_by_category
    # Combine les dépenses fixes et spécifiques
    all_expenses = monthly_fixed_expenses.includes(:category).to_a + specific_expenses.includes(:category).to_a

    # Groupe par nom de catégorie et somme les montants
    all_expenses.group_by { |e| e.category.name }.transform_values do |expenses|
      expenses.sum(&:amount)
    end
  end

  private

  def set_default_name
    self.name = formatted_month_year
  end

  def copy_fixed_expenses
    # Copie uniquement les dépenses fixes de l'utilisateur
    user.fixed_expenses.find_each do |fixed_expense|
      monthly_fixed_expenses.create!(
        name: fixed_expense.name,
        amount: fixed_expense.amount,
        category_id: fixed_expense.category_id,
        description: fixed_expense.description
      )
    end
  end
end
