Rails.application.routes.draw do
  # Budgets mensuels avec routes imbriquées
  resources :monthly_budgets do
  collection do
    get "statistics"
  end
  resources :incomes, only: [ :new, :create, :edit, :update, :destroy ]
  resources :specific_expenses, only: [ :new, :create, :edit, :update, :destroy ]
  end

  resources :fixed_expenses

  # Page d'accueil
  root "monthly_budgets#index"

  get "up" => "rails/health#show", as: :rails_health_check
end
