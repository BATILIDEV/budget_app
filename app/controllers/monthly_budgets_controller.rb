class MonthlyBudgetsController < ApplicationController
  before_action :set_monthly_budget, only: [ :show, :edit, :update, :destroy, :export_pdf, :export_excel, :send_email ]

  def index
    redirect_to dashboard_path
  end

  def show
    respond_to do |format|
      format.html
      format.pdf { render_pdf }
      format.xlsx { render_excel }
    end
  end

  def new
    @monthly_budget = current_user.monthly_budgets.new
  end

  def create
    @monthly_budget = current_user.monthly_budgets.new(monthly_budget_params)

    if @monthly_budget.save
      redirect_to @monthly_budget, notice: t("messages.budget_created")
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    if @monthly_budget.update(monthly_budget_params)
      redirect_to @monthly_budget, notice: t("messages.budget_updated")
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @monthly_budget.destroy!
    redirect_to monthly_budgets_path, notice: t("messages.budget_deleted")
  end

  def statistics
    @monthly_budgets = current_user.monthly_budgets.order(year: :asc, month: :asc).limit(12)
  end

  def export_pdf
    render_pdf
  end

  def export_excel
    render_excel
  end

  def send_email
    recipient_email = params[:email]
    format = params[:format_type]&.to_sym || :pdf

    if recipient_email.blank?
      redirect_to @monthly_budget, alert: t('mailer.budget.error')
      return
    end

    begin
      BudgetMailer.send_budget(@monthly_budget, recipient_email, format: format).deliver_now
      redirect_to @monthly_budget, notice: t('mailer.budget.success', email: recipient_email)
    rescue => e
      redirect_to @monthly_budget, alert: "#{t('mailer.budget.error')}: #{e.message}"
    end
  end

  private

  def set_monthly_budget
    @monthly_budget = current_user.monthly_budgets.find(params[:id])
  end

  def monthly_budget_params
    params.require(:monthly_budget).permit(:month, :year, :name)
  end

  def render_pdf
    pdf = MonthlyBudgetPdf.new(@monthly_budget)
    send_data pdf.render,
              filename: "budget_#{@monthly_budget.formatted_month_year.parameterize}.pdf",
              type: "application/pdf",
              disposition: "attachment"
  end

  def render_excel
    respond_to do |format|
      format.xlsx {
        response.headers["Content-Disposition"] = "attachment; filename=budget_#{@monthly_budget.formatted_month_year.parameterize}.xlsx"
      }
    end
  end
end
