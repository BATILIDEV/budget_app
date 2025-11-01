Rails.application.routes.draw do
  # Locale switcher
  scope "(:locale)", locale: /#{I18n.available_locales.join("|")}/ do
    devise_for :users

    root "dashboard#index"
    get "dashboard", to: "dashboard#index"

    resources :monthly_budgets do
      member do
        get "export_pdf"
        get "export_excel"
        post "send_email"
      end
      collection do
        get "statistics"
      end
      resources :incomes, only: [ :new, :create, :edit, :update, :destroy ]
      resources :specific_expenses, only: [ :new, :create, :edit, :update, :destroy ]
    end

    resources :fixed_expenses
    resources :categories, except: [ :show ]
  end

  # Redirect root to default locale
  get "/", to: redirect("/#{I18n.default_locale}")

  get "up" => "rails/health#show", as: :rails_health_check
end
