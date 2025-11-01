class Category < ApplicationRecord
  belongs_to :user
  has_many :fixed_expenses, dependent: :restrict_with_error
  has_many :specific_expenses, dependent: :restrict_with_error
  has_many :monthly_fixed_expenses, dependent: :restrict_with_error

  validates :name, presence: true, length: { minimum: 2, maximum: 50 }
  validates :name, uniqueness: { scope: :user_id, message: "existe déjà pour cet utilisateur" }
  validates :color, format: { with: /\A#[0-9A-F]{6}\z/i, allow_blank: true }

  scope :ordered, -> { order(:name) }

  # Méthode pour obtenir le nom traduit
  def translated_name
    case I18n.locale
    when :en
      name_en.presence || name
    else
      name
    end
  end
end
