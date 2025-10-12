json.extract! fixed_expense, :id, :name, :amount, :category, :description, :created_at, :updated_at
json.url fixed_expense_url(fixed_expense, format: :json)
