class AddCategoryToMonthlyFixedExpenses < ActiveRecord::Migration[8.0]
  def up
    # Ajouter la colonne category_id
    add_reference :monthly_fixed_expenses, :category, null: true, foreign_key: true
    
    # Migrer les données existantes
    MonthlyFixedExpense.find_each do |expense|
      # Trouver l'utilisateur via monthly_budget
      user = expense.monthly_budget.user
      
      # Récupérer la catégorie "Autre" pour cet utilisateur
      autre_category = user.categories.find_by(name: 'Autre')
      
      # Si pas de catégorie "Autre", la créer
      unless autre_category
        autre_category = user.categories.create!(
          name: 'Autre',
          icon: '📌',
          color: '#6B7280'
        )
      end
      
      if expense.category.present?
        # Chercher la catégorie correspondante
        category = user.categories.find_by(name: expense.category)
        target_category_id = category ? category.id : autre_category.id
      else
        # Si pas de catégorie, utiliser "Autre"
        target_category_id = autre_category.id
      end
      
      expense.update_column(:category_id, target_category_id)
    end
    
    # Vérifier qu'il n'y a plus de NULL
    if MonthlyFixedExpense.where(category_id: nil).exists?
      raise "Il reste des monthly_fixed_expenses sans category_id"
    end
    
    # Supprimer l'ancienne colonne
    remove_column :monthly_fixed_expenses, :category if column_exists?(:monthly_fixed_expenses, :category)
    
    # Rendre category_id obligatoire
    change_column_null :monthly_fixed_expenses, :category_id, false
  end
  
  def down
    # Rendre category_id nullable d'abord
    change_column_null :monthly_fixed_expenses, :category_id, true
    
    # Rollback: recréer l'ancienne colonne
    add_column :monthly_fixed_expenses, :category, :string unless column_exists?(:monthly_fixed_expenses, :category)
    
    # Restaurer les valeurs
    MonthlyFixedExpense.find_each do |expense|
      if expense.category_id
        category = Category.find_by(id: expense.category_id)
        expense.update_column(:category, category&.name) if category
      end
    end
    
    # Supprimer la référence
    remove_reference :monthly_fixed_expenses, :category
  end
end
