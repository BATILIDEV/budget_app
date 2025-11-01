class DashboardController < ApplicationController
  def index
    @year = params[:year]&.to_i || Date.today.year

    # Tous les budgets de l'utilisateur
    @all_budgets = current_user.monthly_budgets.order(year: :desc, month: :desc)

    # Budgets de l'année sélectionnée
    @yearly_budgets = current_user.monthly_budgets
                                   .where(year: @year)
                                   .order(month: :asc)

    # Budgets des 12 derniers mois
    @recent_budgets = current_user.monthly_budgets
                                   .order(year: :desc, month: :desc)
                                   .limit(12)
                                   .reverse

    # KPIs
    calculate_kpis

    # Top catégories
    calculate_top_categories

    # Années disponibles
    @available_years = current_user.monthly_budgets.pluck(:year).uniq.sort.reverse
  end

  private

  def calculate_kpis
    if @yearly_budgets.any?
      @total_income_year = @yearly_budgets.sum(&:total_incomes)
      @total_expenses_year = @yearly_budgets.sum(&:total_expenses)
      @total_balance_year = @total_income_year - @total_expenses_year
      @avg_monthly_income = @total_income_year / @yearly_budgets.count
      @avg_monthly_expenses = @total_expenses_year / @yearly_budgets.count
      @avg_monthly_balance = @total_balance_year / @yearly_budgets.count
      @savings_rate = @total_income_year > 0 ? ((@total_balance_year / @total_income_year) * 100).round(1) : 0
    else
      @total_income_year = 0
      @total_expenses_year = 0
      @total_balance_year = 0
      @avg_monthly_income = 0
      @avg_monthly_expenses = 0
      @avg_monthly_balance = 0
      @savings_rate = 0
    end
  end

  def calculate_top_categories
    # Toutes les dépenses de l'année
    all_expenses = []

    @yearly_budgets.each do |budget|
      all_expenses += budget.monthly_fixed_expenses.includes(:category).map { |e| { category: e.category.name, amount: e.amount } }
      all_expenses += budget.specific_expenses.includes(:category).map { |e| { category: e.category.name, amount: e.amount } }
    end

    # Groupe par catégorie et somme
    @top_categories = all_expenses.group_by { |e| e[:category] }
                                  .transform_values { |expenses| expenses.sum { |e| e[:amount] } }
                                  .sort_by { |_, amount| -amount }
                                  .first(5)
                                  .to_h
  end
end
