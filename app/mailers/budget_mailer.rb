class BudgetMailer < ApplicationMailer
  def send_budget(monthly_budget, recipient_email, format: :pdf)
    @monthly_budget = monthly_budget
    @user = monthly_budget.user

    # Generate the attachment
    if format == :pdf
      pdf = MonthlyBudgetPdf.new(@monthly_budget)
      filename = "budget_#{@monthly_budget.formatted_month_year.parameterize}.pdf"
      attachments[filename] = pdf.render
    elsif format == :excel
      # For Excel, we need to generate it differently as it's a view template
      xlsx_data = render_to_string(
        template: 'monthly_budgets/show',
        formats: [:xlsx],
        locals: { monthly_budget: @monthly_budget }
      )
      filename = "budget_#{@monthly_budget.formatted_month_year.parameterize}.xlsx"
      attachments[filename] = xlsx_data
    end

    mail(
      to: recipient_email,
      subject: I18n.t('mailer.budget.subject', month: @monthly_budget.formatted_month_year)
    )
  end
end
