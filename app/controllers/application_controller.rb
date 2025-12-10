class ApplicationController < ActionController::Base
  protect_from_forgery with: :exception

  helper_method :current_user, :user_signed_in?

  private

  def current_user
    @current_user ||= User.find(session[:user_id]) if session[:user_id]
  end

  def user_signed_in?
    current_user.present?
  end

  def authenticate_user!
    redirect_to login_path unless user_signed_in?
  end

  def current_user=(user)
    session[:user_id] = user&.id
    @current_user = user
  end

  def sign_in(user)
    self.current_user = user
  end

  def sign_out
    self.current_user = nil
    session.destroy
  end

  def handle_unverified_request
    sign_out
    redirect_to login_path, alert: 'Sua sessão expirou. Por favor, faça login novamente.'
  end
end