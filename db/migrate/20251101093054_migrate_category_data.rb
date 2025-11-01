class MigrateCategoryData < ActiveRecord::Migration[8.0]
  def up
    # Catégories par défaut avec icônes et couleurs
    default_categories = [
      { name: 'Logement', icon: '🏠', color: '#3B82F6' },
      { name: 'Factures', icon: '💡', color: '#EF4444' },
      { name: 'Assurance', icon: '🛡️', color: '#10B981' },
      { name: 'Transport', icon: '🚗', color: '#F59E0B' },
      { name: 'Abonnements', icon: '📱', color: '#8B5CF6' },
      { name: 'Alimentation', icon: '🍔', color: '#EC4899' },
      { name: 'Loisirs', icon: '🎮', color: '#06B6D4' },
      { name: 'Epargne', icon: '💰', color: '#10B981' },
      { name: 'Formation', icon: '📚', color: '#6366F1' },
      { name: 'Crédit', icon: '💳', color: '#EF4444' },
      { name: 'Santé', icon: '⚕️', color: '#14B8A6' },
      { name: 'Charité', icon: '🤲', color: '#F97316' },
      { name: 'Autre', icon: '📌', color: '#6B7280' }
    ]

    # Créer les catégories par défaut pour chaque utilisateur
    User.find_each do |user|
      default_categories.each do |cat_data|
        user.categories.create!(cat_data)
      end

      # Migrer les dépenses fixes existantes
      user.fixed_expenses.where.not(category: nil).find_each do |expense|
        category = user.categories.find_by(name: expense.category)
        if category
          expense.update_column(:category_id, category.id)
        end
      end

      # Migrer les dépenses spécifiques existantes
      autre_category = user.categories.find_by(name: 'Autre')
      SpecificExpense.joins(monthly_budget: :user)
                    .where(users: { id: user.id })
                    .find_each do |expense|
        if expense.category.present?
          category = user.categories.find_by(name: expense.category)
          expense.update_column(:category_id, category&.id || autre_category.id)
        else
          # Si pas de catégorie, utiliser "Autre"
          expense.update_column(:category_id, autre_category.id)
        end
      end
    end

    # Maintenant qu'on a migré les données, on peut supprimer l'ancienne colonne
    remove_column :fixed_expenses, :category
    remove_column :specific_expenses, :category

    # Et rendre category_id obligatoire
    change_column_null :fixed_expenses, :category_id, false
    change_column_null :specific_expenses, :category_id, false
  end

  def down
    # Rollback: recréer les anciennes colonnes
    add_column :fixed_expenses, :category, :string
    add_column :specific_expenses, :category, :string

    # Restaurer les valeurs
    FixedExpense.find_each do |expense|
      if expense.category_id
        category = Category.find_by(id: expense.category_id)
        expense.update_column(:category, category&.name)
      end
    end

    SpecificExpense.find_each do |expense|
      if expense.category_id
        category = Category.find_by(id: expense.category_id)
        expense.update_column(:category, category&.name)
      end
    end

    # Rendre category_id nullable
    change_column_null :fixed_expenses, :category_id, true
    change_column_null :specific_expenses, :category_id, true
  end
end
