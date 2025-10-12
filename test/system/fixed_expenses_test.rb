require "application_system_test_case"

class FixedExpensesTest < ApplicationSystemTestCase
  setup do
    @fixed_expense = fixed_expenses(:one)
  end

  test "visiting the index" do
    visit fixed_expenses_url
    assert_selector "h1", text: "Fixed expenses"
  end

  test "should create fixed expense" do
    visit fixed_expenses_url
    click_on "New fixed expense"

    fill_in "Amount", with: @fixed_expense.amount
    fill_in "Category", with: @fixed_expense.category
    fill_in "Description", with: @fixed_expense.description
    fill_in "Name", with: @fixed_expense.name
    click_on "Create Fixed expense"

    assert_text "Fixed expense was successfully created"
    click_on "Back"
  end

  test "should update Fixed expense" do
    visit fixed_expense_url(@fixed_expense)
    click_on "Edit this fixed expense", match: :first

    fill_in "Amount", with: @fixed_expense.amount
    fill_in "Category", with: @fixed_expense.category
    fill_in "Description", with: @fixed_expense.description
    fill_in "Name", with: @fixed_expense.name
    click_on "Update Fixed expense"

    assert_text "Fixed expense was successfully updated"
    click_on "Back"
  end

  test "should destroy Fixed expense" do
    visit fixed_expense_url(@fixed_expense)
    click_on "Destroy this fixed expense", match: :first

    assert_text "Fixed expense was successfully destroyed"
  end
end
