class AddCategoryToMonthlyFixedExpenses < ActiveRecord::Migration[8.0]
  def up
    # Ajouter la colonne category_id
    add_reference :monthly_fixed_expenses, :category, null: true, foreign_key: true

    # Migrer les données existantes
    MonthlyFixedExpense.find_each do |expense|
      if expense.category.present?
        # Trouver l'utilisateur via monthly_budget
        user = expense.monthly_budget.user
        category = user.categories.find_by(name: expense.category)

        if category
          expense.update_column(:category_id, category.id)
        else
          # Si la catégorie n'existe pas, utiliser "Autre"
          autre_category = user.categories.find_by(name: 'Autre')
          expense.update_column(:category_id, autre_category&.id)
        end
      end
    end

    # Supprimer l'ancienne colonne
    remove_column :monthly_fixed_expenses, :category

    # Rendre category_id obligatoire
    change_column_null :monthly_fixed_expenses, :category_id, false
  end

  def down
    # Rollback: recréer l'ancienne colonne
    add_column :monthly_fixed_expenses, :category, :string

    # Restaurer les valeurs
    MonthlyFixedExpense.find_each do |expense|
      if expense.category_id
        category = Category.find_by(id: expense.category_id)
        expense.update_column(:category, category&.name)
      end
    end

    # Rendre category_id nullable et supprimer la référence
    change_column_null :monthly_fixed_expenses, :category_id, true
    remove_reference :monthly_fixed_expenses, :category
  end
end
