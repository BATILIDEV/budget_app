# This file is auto-generated from the current state of the database. Instead
# of editing this file, please use the migrations feature of Active Record to
# incrementally modify your database, and then regenerate this schema definition.
#
# This file is the source Rails uses to define your schema when running `bin/rails
# db:schema:load`. When creating a new database, `bin/rails db:schema:load` tends to
# be faster and is potentially less error prone than running all of your
# migrations from scratch. Old migrations may fail to apply correctly if those
# migrations use external dependencies or application code.
#
# It's strongly recommended that you check this file into your version control system.

ActiveRecord::Schema[8.0].define(version: 2025_11_01_103509) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "categories", force: :cascade do |t|
    t.string "name", null: false
    t.string "icon"
    t.string "color"
    t.bigint "user_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "name_en"
    t.index ["user_id", "name"], name: "index_categories_on_user_id_and_name", unique: true
    t.index ["user_id"], name: "index_categories_on_user_id"
  end

  create_table "fixed_expenses", force: :cascade do |t|
    t.string "name"
    t.decimal "amount"
    t.text "description"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.bigint "user_id", null: false
    t.bigint "category_id", null: false
    t.index ["category_id"], name: "index_fixed_expenses_on_category_id"
    t.index ["user_id"], name: "index_fixed_expenses_on_user_id"
  end

  create_table "incomes", force: :cascade do |t|
    t.bigint "monthly_budget_id", null: false
    t.string "name"
    t.decimal "amount"
    t.text "description"
    t.date "date"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["monthly_budget_id"], name: "index_incomes_on_monthly_budget_id"
  end

  create_table "monthly_budgets", force: :cascade do |t|
    t.integer "month"
    t.integer "year"
    t.string "name"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.bigint "user_id", null: false
    t.index ["user_id"], name: "index_monthly_budgets_on_user_id"
    t.index ["year", "month"], name: "index_monthly_budgets_on_year_and_month", unique: true
  end

  create_table "monthly_fixed_expenses", force: :cascade do |t|
    t.bigint "monthly_budget_id", null: false
    t.string "name"
    t.decimal "amount"
    t.text "description"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.bigint "category_id", null: false
    t.index ["category_id"], name: "index_monthly_fixed_expenses_on_category_id"
    t.index ["monthly_budget_id"], name: "index_monthly_fixed_expenses_on_monthly_budget_id"
  end

  create_table "specific_expenses", force: :cascade do |t|
    t.bigint "monthly_budget_id", null: false
    t.string "name"
    t.decimal "amount"
    t.text "description"
    t.date "date"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.bigint "category_id", null: false
    t.index ["category_id"], name: "index_specific_expenses_on_category_id"
    t.index ["monthly_budget_id"], name: "index_specific_expenses_on_monthly_budget_id"
  end

  create_table "users", force: :cascade do |t|
    t.string "email", default: "", null: false
    t.string "encrypted_password", default: "", null: false
    t.string "reset_password_token"
    t.datetime "reset_password_sent_at"
    t.datetime "remember_created_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["email"], name: "index_users_on_email", unique: true
    t.index ["reset_password_token"], name: "index_users_on_reset_password_token", unique: true
  end

  add_foreign_key "categories", "users"
  add_foreign_key "fixed_expenses", "categories"
  add_foreign_key "fixed_expenses", "users"
  add_foreign_key "incomes", "monthly_budgets"
  add_foreign_key "monthly_budgets", "users"
  add_foreign_key "monthly_fixed_expenses", "categories"
  add_foreign_key "monthly_fixed_expenses", "monthly_budgets"
  add_foreign_key "specific_expenses", "categories"
  add_foreign_key "specific_expenses", "monthly_budgets"
end
