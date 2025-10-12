class IncomesController < ApplicationController
  before_action :set_monthly_budget
  before_action :set_income, only: [ :edit, :update, :destroy ]

  def new
    @income = @monthly_budget.incomes.build
    # Pré-rempli la date avec le premier jour du mois
    @income.date = Date.new(@monthly_budget.year, @monthly_budget.month, 1)
  end

  def create
    @income = @monthly_budget.incomes.build(income_params)

    if @income.save
      redirect_to @monthly_budget, notice: "💰 Revenu ajouté avec succès !"
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    if @income.update(income_params)
      redirect_to @monthly_budget, notice: "✅ Revenu modifié avec succès !"
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @income.destroy!
    redirect_to @monthly_budget, notice: "🗑️ Revenu supprimé avec succès !"
  end

  private

  def set_monthly_budget
    @monthly_budget = MonthlyBudget.find(params[:monthly_budget_id])
  end

  def set_income
    @income = @monthly_budget.incomes.find(params[:id])
  end

  def income_params
    params.require(:income).permit(:name, :amount, :description, :date)
  end
end
