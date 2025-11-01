class MonthlyBudgetPdf
  include Prawn::View

  def initialize(monthly_budget)
    @monthly_budget = monthly_budget
    @document = Prawn::Document.new(page_size: "A4", margin: 40)
    build_pdf
  end

  private

  def build_pdf
    # En-tête
    text I18n.t('budgets.title'), size: 24, style: :bold, align: :center
    move_down 10
    text @monthly_budget.formatted_month_year, size: 18, align: :center, color: "5f6368"
    move_down 20
    stroke_horizontal_rule
    move_down 20

    # Résumé
    summary_section
    move_down 20

    # Dépenses fixes
    fixed_expenses_section
    move_down 20

    # Dépenses spécifiques
    specific_expenses_section
    move_down 20

    # Revenus
    incomes_section
    move_down 20

    # Total final
    final_totals_section

    # Footer
    number_pages I18n.t('exports.page_count'),
                 at: [ bounds.right - 150, 0 ],
                 align: :right,
                 size: 9,
                 color: "5f6368"
  end

  def summary_section
  text I18n.t('exports.summary'), size: 16, style: :bold
  move_down 10

  balance_value = @monthly_budget.balance
  balance_color = balance_value >= 0 ? "e8f5e9" : "fce4ec"

  data = [
    [ I18n.t('exports.total_incomes'), format_currency(@monthly_budget.total_incomes) ],
    [ I18n.t('exports.fixed_expenses'), format_currency(@monthly_budget.total_fixed_expenses) ],
    [ I18n.t('exports.specific_expenses'), format_currency(@monthly_budget.total_specific_expenses) ],
    [ I18n.t('exports.total_expenses'), format_currency(@monthly_budget.total_expenses) ],
    [ "", "" ],
    [ I18n.t('exports.balance'), format_currency(balance_value) ]
  ]

    table(data, width: bounds.width, cell_style: { borders: [], padding: [ 5, 10 ] }) do
      row(5).font_style = :bold
      row(5).size = 14
      row(5).background_color = balance_color
      columns(1).align = :right
    end
  end

  def fixed_expenses_section
    text I18n.t('exports.fixed_expenses'), size: 14, style: :bold
    move_down 10

    if @monthly_budget.monthly_fixed_expenses.any?
      data = [ [ I18n.t('budget_show.name'), I18n.t('budget_show.category'), I18n.t('budget_show.amount') ] ]

      @monthly_budget.monthly_fixed_expenses.each do |expense|
        data << [
          expense.name,
          expense.category.translated_name,
          format_currency(expense.amount)
        ]
      end

      data << [ "", I18n.t('budget_show.total').upcase, format_currency(@monthly_budget.total_fixed_expenses) ]

      table(data, width: bounds.width, header: true) do
        row(0).font_style = :bold
        row(0).background_color = "f8f9fa"
        row(-1).font_style = :bold
        row(-1).background_color = "fff3e0"
        columns(2).align = :right
      end
    else
      text I18n.t('exports.no_fixed_expenses'), color: "5f6368", style: :italic
    end
  end

  def specific_expenses_section
    text I18n.t('exports.specific_expenses'), size: 14, style: :bold
    move_down 10

    if @monthly_budget.specific_expenses.any?
      data = [ [ I18n.t('budget_show.name'), I18n.t('budget_show.category'), I18n.t('budget_show.date'), I18n.t('budget_show.amount') ] ]

      @monthly_budget.specific_expenses.ordered_by_date.each do |expense|
        data << [
          expense.name,
          expense.category.translated_name,
          expense.date.strftime("%d/%m/%Y"),
          format_currency(expense.amount)
        ]
      end

      data << [ "", "", I18n.t('budget_show.total').upcase, format_currency(@monthly_budget.total_specific_expenses) ]

      table(data, width: bounds.width, header: true) do
        row(0).font_style = :bold
        row(0).background_color = "f8f9fa"
        row(-1).font_style = :bold
        row(-1).background_color = "f3e5f5"
        columns(3).align = :right
      end
    else
      text I18n.t('exports.no_specific_expenses'), color: "5f6368", style: :italic
    end
  end

  def incomes_section
    text I18n.t('budget_show.incomes_title'), size: 14, style: :bold
    move_down 10

    if @monthly_budget.incomes.any?
      data = [ [ I18n.t('budget_show.name'), I18n.t('budget_show.date'), I18n.t('budget_show.amount') ] ]

      @monthly_budget.incomes.ordered_by_date.each do |income|
        data << [
          income.name,
          income.date.strftime("%d/%m/%Y"),
          format_currency(income.amount)
        ]
      end

      data << [ "", I18n.t('budget_show.total').upcase, format_currency(@monthly_budget.total_incomes) ]

      table(data, width: bounds.width, header: true) do
        row(0).font_style = :bold
        row(0).background_color = "f8f9fa"
        row(-1).font_style = :bold
        row(-1).background_color = "e8f5e9"
        columns(2).align = :right
      end
    else
      text I18n.t('exports.no_incomes'), color: "5f6368", style: :italic
    end
  end

  def final_totals_section
    stroke_horizontal_rule
    move_down 10

    balance_value = @monthly_budget.balance
    balance_color = balance_value >= 0 ? "34a853" : "ea4335"

    text "#{I18n.t('exports.final_balance')} : #{format_currency(balance_value)}",
      size: 18,
      style: :bold,
      align: :right,
      color: balance_color
  end

  def format_currency(amount)
    ActionController::Base.helpers.number_to_currency(
      amount,
      unit: "€",
      separator: ",",
      delimiter: " ",
      format: "%n %u",
      precision: 2
    )
  end
end
