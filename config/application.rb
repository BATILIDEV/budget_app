require_relative "boot"

require "rails/all"

Bundler.require(*Rails.groups)

module BudgetApp
  class Application < Rails::Application
    config.load_defaults 7.1
    config.autoload_lib(ignore: %w[assets tasks])

    config.i18n.available_locales = [ :fr, :en, :ar, :id ]
    config.i18n.default_locale = :fr
    config.i18n.fallbacks = true
  end
end
