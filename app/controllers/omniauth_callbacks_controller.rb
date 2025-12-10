class OmniauthCallbacksController < ApplicationController
  skip_before_action :verify_authenticity_token

  def create
    auth_hash = request.env['omniauth.auth']

    begin
      user = User.from_omniauth(auth_hash)
      sign_in(user)

      # Update last login time
      user.update!(last_login_at: Time.current)

      # Handle different response formats
      if request.xhr? || request.format.json?
        render json: {
          success: true,
          user: user.as_json(only: [:id, :name, :email, :avatar_url]),
          message: 'Login realizado com sucesso'
        }
      else
        # Redirect to frontend with user data
        redirect_params = {
          login_success: 'true',
          user_name: user.name,
          user_email: user.email,
          user_avatar: user.avatar_url
        }
        redirect_to "#{ENV['FRONTEND_URL'] || 'http://localhost:3000'}?#{redirect_params.to_query}"
      end
    rescue => e
      Rails.logger.error "OAuth authentication error: #{e.message}"

      if request.xhr? || request.format.json?
        render json: {
          success: false,
          error: 'Erro durante a autenticação',
          details: e.message
        }, status: :internal_server_error
      else
        redirect_to "#{ENV['FRONTEND_URL'] || 'http://localhost:3000'}?error=authentication_failed"
      end
    end
  end

  def failure
    error_message = params[:message] || 'Autenticação cancelada'

    if request.xhr? || request.format.json?
      render json: {
        success: false,
        error: error_message
      }, status: :unauthorized
    else
      redirect_to "#{ENV['FRONTEND_URL'] || 'http://localhost:3000'}?error=#{CGI.escape(error_message)}"
    end
  end

  def passthru
    render plain: 'Passthru', status: :ok
  end
end