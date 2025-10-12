Rails.application.routes.draw do
  devise_for :users

  root "dashboard#index"
  get "dashboard", to: "dashboard#index"

  resources :monthly_budgets do
    member do
      get "export_pdf"
      get "export_excel"
    end
    collection do
      get "statistics"
    end
    resources :incomes, only: [ :new, :create, :edit, :update, :destroy ]
    resources :specific_expenses, only: [ :new, :create, :edit, :update, :destroy ]
  end

  resources :fixed_expenses

  get "up" => "rails/health#show", as: :rails_health_check
end
