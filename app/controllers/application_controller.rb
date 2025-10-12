class ApplicationController < ActionController::Base
  include LocaleConcern
  before_action :authenticate_user!

  before_action :set_locale_from_session

  private

  def set_locale_from_session
    if params[:locale].present?
      session[:locale] = params[:locale]
      I18n.locale = params[:locale]
    elsif session[:locale].present?
      I18n.locale = session[:locale]
    end
  end

  def default_url_options
    { locale: I18n.locale }
  end
end
