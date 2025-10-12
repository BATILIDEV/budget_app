class SpecificExpensesController < ApplicationController
  before_action :set_monthly_budget
  before_action :set_specific_expense, only: [ :edit, :update, :destroy ]

  def new
    @specific_expense = @monthly_budget.specific_expenses.build
    # Pré-rempli la date avec aujourd'hui (si dans le bon mois)
    today = Date.today
    if today.year == @monthly_budget.year && today.month == @monthly_budget.month
      @specific_expense.date = today
    else
      @specific_expense.date = Date.new(@monthly_budget.year, @monthly_budget.month, 1)
    end
  end

  def create
    @specific_expense = @monthly_budget.specific_expenses.build(specific_expense_params)

    if @specific_expense.save
      redirect_to @monthly_budget, notice: "🛒 Dépense ajoutée avec succès !"
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    if @specific_expense.update(specific_expense_params)
      redirect_to @monthly_budget, notice: "✅ Dépense modifiée avec succès !"
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @specific_expense.destroy!
    redirect_to @monthly_budget, notice: "🗑️ Dépense supprimée avec succès !"
  end

  private

  def set_monthly_budget
    @monthly_budget = MonthlyBudget.find(params[:monthly_budget_id])
  end

  def set_specific_expense
    @specific_expense = @monthly_budget.specific_expenses.find(params[:id])
  end

  def specific_expense_params
    params.require(:specific_expense).permit(:name, :amount, :category, :description, :date)
  end
end
