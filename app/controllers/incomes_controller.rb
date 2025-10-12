class IncomesController < ApplicationController
  before_action :set_monthly_budget
  before_action :set_income, only: [ :edit, :update, :destroy ]

  def new
    @income = @monthly_budget.incomes.build
    today = Date.today
    if today.year == @monthly_budget.year && today.month == @monthly_budget.month
      @income.date = today
    else
      @income.date = Date.new(@monthly_budget.year, @monthly_budget.month, 1)
    end
  end

  def create
    @income = @monthly_budget.incomes.build(income_params)

    if @income.save
      redirect_to @monthly_budget, notice: t("messages.income_added")
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    if @income.update(income_params)
      redirect_to @monthly_budget, notice: t("messages.income_updated")
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @income.destroy!
    redirect_to @monthly_budget, notice: t("messages.income_deleted")
  end

  private

  def set_monthly_budget
    @monthly_budget = current_user.monthly_budgets.find(params[:monthly_budget_id])
  end

  def set_income
    @income = @monthly_budget.incomes.find(params[:id])
  end

  def income_params
    params.require(:income).permit(:name, :amount, :description, :date)
  end
end
