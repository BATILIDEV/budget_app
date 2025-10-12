class MonthlyBudgetsController < ApplicationController
  before_action :set_monthly_budget, only: [ :show, :edit, :update, :destroy ]

  def index
    @monthly_budgets = current_user.monthly_budgets.order(year: :desc, month: :desc)
  end

  def show
    # @monthly_budget déjà chargé par before_action
  end

  def new
    @monthly_budget = current_user.monthly_budgets.new
  end

  def create
    @monthly_budget = current_user.monthly_budgets.new(monthly_budget_params)

    if @monthly_budget.save
      redirect_to @monthly_budget, notice: "Budget créé avec succès ! Les dépenses fixes ont été copiées."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    if @monthly_budget.update(monthly_budget_params)
      redirect_to @monthly_budget, notice: "Budget mis à jour avec succès."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @monthly_budget.destroy!
    redirect_to monthly_budgets_path, notice: "Budget supprimé avec succès."
  end

  def statistics
    @monthly_budgets = current_user.monthly_budgets.order(year: :asc, month: :asc).limit(12)
  end

  private

  def set_monthly_budget
    @monthly_budget = current_user.monthly_budgets.find(params[:id])
  end

  def monthly_budget_params
    params.require(:monthly_budget).permit(:month, :year, :name)
  end
end
