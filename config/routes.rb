Rails.application.routes.draw do
  devise_for :users

  # Dashboard comme page d'accueil
  root "dashboard#index"

  # Dashboard
  get "dashboard", to: "dashboard#index"

  resources :monthly_budgets do
    collection do
      get "statistics"
    end
    resources :incomes, only: [ :new, :create, :edit, :update, :destroy ]
    resources :specific_expenses, only: [ :new, :create, :edit, :update, :destroy ]
  end

  resources :fixed_expenses

  get "up" => "rails/health#show", as: :rails_health_check
end
