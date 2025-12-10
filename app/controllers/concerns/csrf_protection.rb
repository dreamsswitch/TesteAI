module CsrfProtection
  extend ActiveSupport::Concern

  included do
    before_action :verify_request_origin
  end

  private

  def verify_request_origin
    if request.get?
      return true
    end

    # Skip CSRF verification for API requests with valid JWT
    return true if api_request_with_valid_token?

    # Verify CSRF token for non-API requests
    verified_request? || handle_unverified_request
  end

  def api_request_with_valid_token?
    return false unless request.path.start_with?('/api/')

    auth_header = request.headers['Authorization']
    return false unless auth_header&.start_with?('Bearer ')

    token = auth_header.split(' ').last
    return false unless token

    begin
      decoded = JWT.decode(token, Rails.application.secrets.secret_key_base, true, { algorithm: 'HS256' })
      user_id = decoded[0]['user_id']
      User.exists?(id: user_id)
    rescue JWT::ExpiredSignature, JWT::VerificationError, JWT::DecodeError
      false
    end
  end

  def verified_request?
    return false unless request.session[:user_id] || request.headers['Authorization']

    # For session-based authentication
    if request.session[:user_id]
      valid_authenticity_token?(session) || valid_authenticity_token?(request.headers['X-CSRF-Token'])
    else
      # For token-based authentication, we don't use CSRF tokens
      true
    end
  end

  def handle_unverified_request
    # For API requests, return JSON error
    if request.path.start_with?('/api/')
      render json: {
        error: 'CSRF token verification failed',
        message: 'Ação não permitida. Por favor, recarregue a página e tente novamente.'
      }, status: :forbidden
    else
      # For web requests, handle with default Rails behavior
      super
    end
  end

  def authenticated_with_session?
    request.session[:user_id].present?
  end

  def authenticated_with_token?
    auth_header = request.headers['Authorization']
    auth_header&.start_with?('Bearer ')
  end
end