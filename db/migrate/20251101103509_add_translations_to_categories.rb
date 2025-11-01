class AddTranslationsToCategories < ActiveRecord::Migration[8.0]
  def up
    add_column :categories, :name_en, :string

    # Populate English translations for default categories
    translations = {
      'Logement' => 'Housing',
      'Factures' => 'Bills',
      'Assurance' => 'Insurance',
      'Transport' => 'Transport',
      'Abonnements' => 'Subscriptions',
      'Alimentation' => 'Food',
      'Loisirs' => 'Leisure',
      'Épargne' => 'Savings',
      'Formation' => 'Education',
      'Crédit' => 'Credit',
      'Santé' => 'Health',
      'Charité' => 'Charity',
      'Autre' => 'Other'
    }

    translations.each do |french_name, english_name|
      Category.where(name: french_name).update_all(name_en: english_name)
    end
  end

  def down
    remove_column :categories, :name_en
  end
end
