# Preview all emails at http://localhost:3000/rails/mailers/budget_mailer
class BudgetMailerPreview < ActionMailer::Preview
  # Preview this email at http://localhost:3000/rails/mailers/budget_mailer/send_budget
  def send_budget
    BudgetMailer.send_budget
  end
end
