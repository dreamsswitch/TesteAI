module Authenticable
  extend ActiveSupport::Concern

  included do
    before_action :authenticate_user_from_token!
  end

  protected

  def authenticate_user_from_token!
    # Check for token in Authorization header or session
    user = token_user || session_user

    if user&.active?
      sign_in(user)
    else
      handle_unauthenticated_request
    end
  end

  def token_user
    token = request.headers['Authorization']&.split(' ')&.last
    return nil unless token

    begin
      decoded = JWT.decode(token, Rails.application.secrets.secret_key_base, true, { algorithm: 'HS256' })
      user_id = decoded[0]['user_id']
      User.find_by(id: user_id)
    rescue JWT::ExpiredSignature, JWT::VerificationError, JWT::DecodeError
      nil
    end
  end

  def session_user
    User.find_by(id: session[:user_id])
  end

  def handle_unauthenticated_request
    if request.xhr? || request.format.json?
      render json: {
        error: 'Não autorizado',
        message: 'Você precisa estar autenticado para acessar este recurso'
      }, status: :unauthorized
    else
      redirect_to login_path, alert: 'Você precisa estar autenticado para acessar esta página'
    end
  end

  def generate_auth_token(user)
    payload = {
      user_id: user.id,
      exp: 24.hours.from_now.to_i
    }
    JWT.encode(payload, Rails.application.secrets.secret_key_base, 'HS256')
  end

  def current_user_can_access_resource?(resource)
    return false unless current_user && resource

    # Admin users can access everything
    return true if current_user.admin?

    # Users can access their own resources
    if resource.respond_to?(:user_id)
      resource.user_id == current_user.id
    elsif resource.is_a?(User)
      resource.id == current_user.id
    else
      false
    end
  end

  def authorize_access!(resource)
    unless current_user_can_access_resource?(resource)
      handle_unauthorized_resource_access
    end
  end

  def handle_unauthorized_resource_access
    if request.xhr? || request.format.json?
      render json: {
        error: 'Acesso negado',
        message: 'Você não tem permissão para acessar este recurso'
      }, status: :forbidden
    else
      redirect_to root_path, alert: 'Você não tem permissão para acessar esta página'
    end
  end
end