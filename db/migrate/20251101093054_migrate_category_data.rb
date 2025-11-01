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
        # Utiliser find_or_create_by pour éviter les doublons
        user.categories.find_or_create_by!(name: cat_data[:name]) do |category|
          category.icon = cat_data[:icon]
          category.color = cat_data[:color]
        end
      end
      
      # Récupérer la catégorie "Autre" pour ce user
      autre_category = user.categories.find_by(name: 'Autre')
      
      # Migrer les dépenses fixes existantes
      user.fixed_expenses.where.not(category: nil).find_each do |expense|
        category = user.categories.find_by(name: expense.category)
        target_category_id = category ? category.id : autre_category.id
        expense.update_column(:category_id, target_category_id)
      end
      
      # Assigner "Autre" aux dépenses fixes sans catégorie
      user.fixed_expenses.where(category: nil, category_id: nil).update_all(category_id: autre_category.id)
      
      # Migrer les dépenses spécifiques existantes
      SpecificExpense.joins(monthly_budget: :user)
                     .where(users: { id: user.id })
                     .find_each do |expense|
        if expense.category.present?
          category = user.categories.find_by(name: expense.category)
          target_category_id = category ? category.id : autre_category.id
        else
          target_category_id = autre_category.id
        end
        expense.update_column(:category_id, target_category_id)
      end
    end
    
    # Vérifier qu'il n'y a plus de NULL avant de supprimer les colonnes
    if FixedExpense.where(category_id: nil).exists?
      raise "Il reste des fixed_expenses sans category_id"
    end
    
    if SpecificExpense.where(category_id: nil).exists?
      raise "Il reste des specific_expenses sans category_id"
    end
    
    # Maintenant qu'on a migré les données, on peut supprimer l'ancienne colonne
    remove_column :fixed_expenses, :category if column_exists?(:fixed_expenses, :category)
    remove_column :specific_expenses, :category if column_exists?(:specific_expenses, :category)
    
    # Et rendre category_id obligatoire
    change_column_null :fixed_expenses, :category_id, false
    change_column_null :specific_expenses, :category_id, false
  end
  
  def down
    # Rendre category_id nullable d'abord
    change_column_null :fixed_expenses, :category_id, true
    change_column_null :specific_expenses, :category_id, true
    
    # Rollback: recréer les anciennes colonnes
    add_column :fixed_expenses, :category, :string unless column_exists?(:fixed_expenses, :category)
    add_column :specific_expenses, :category, :string unless column_exists?(:specific_expenses, :category)
    
    # Restaurer les valeurs
    FixedExpense.find_each do |expense|
      if expense.category_id
        category = Category.find_by(id: expense.category_id)
        expense.update_column(:category, category&.name) if category
      end
    end
    
    SpecificExpense.find_each do |expense|
      if expense.category_id
        category = Category.find_by(id: expense.category_id)
        expense.update_column(:category, category&.name) if category
      end
    end
  end
end
