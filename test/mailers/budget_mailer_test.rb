require "test_helper"

class BudgetMailerTest < ActionMailer::TestCase
  test "send_budget" do
    mail = BudgetMailer.send_budget
    assert_equal "Send budget", mail.subject
    assert_equal [ "to@example.org" ], mail.to
    assert_equal [ "from@example.com" ], mail.from
    assert_match "Hi", mail.body.encoded
  end
end
