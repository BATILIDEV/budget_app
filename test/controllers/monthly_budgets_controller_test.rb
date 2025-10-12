require "test_helper"

class MonthlyBudgetsControllerTest < ActionDispatch::IntegrationTest
  test "should get index" do
    get monthly_budgets_index_url
    assert_response :success
  end

  test "should get show" do
    get monthly_budgets_show_url
    assert_response :success
  end

  test "should get new" do
    get monthly_budgets_new_url
    assert_response :success
  end

  test "should get create" do
    get monthly_budgets_create_url
    assert_response :success
  end
end
