class FixedExpensesController < ApplicationController
  before_action :set_fixed_expense, only: %i[ show edit update destroy ]

  def index
    @fixed_expenses = current_user.fixed_expenses
  end

  def show
  end

  def new
    @fixed_expense = current_user.fixed_expenses.new
  end

  def edit
  end

  def create
    @fixed_expense = current_user.fixed_expenses.new(fixed_expense_params)

    respond_to do |format|
      if @fixed_expense.save
        format.html { redirect_to @fixed_expense, notice: "Fixed expense was successfully created." }
        format.json { render :show, status: :created, location: @fixed_expense }
      else
        format.html { render :new, status: :unprocessable_entity }
        format.json { render json: @fixed_expense.errors, status: :unprocessable_entity }
      end
    end
  end

  def update
    respond_to do |format|
      if @fixed_expense.update(fixed_expense_params)
        format.html { redirect_to @fixed_expense, notice: "Fixed expense was successfully updated." }
        format.json { render :show, status: :ok, location: @fixed_expense }
      else
        format.html { render :edit, status: :unprocessable_entity }
        format.json { render json: @fixed_expense.errors, status: :unprocessable_entity }
      end
    end
  end

  def destroy
    @fixed_expense.destroy!

    respond_to do |format|
      format.html { redirect_to fixed_expenses_path, status: :see_other, notice: "Fixed expense was successfully destroyed." }
      format.json { head :no_content }
    end
  end

  private

  def set_fixed_expense
    @fixed_expense = current_user.fixed_expenses.find(params[:id])
  end

  def fixed_expense_params
    params.require(:fixed_expense).permit(:name, :amount, :category_id, :description)
  end
end
