class SessionsController < ApplicationController
  skip_before_action :verify_authenticity_token, only: [:destroy]

  def new
    redirect_to '/auth/google_oauth2'
  end

  def destroy
    sign_out
    if request.xhr? || request.format.json?
      render json: { success: true, message: 'Logout realizado com sucesso' }
    else
      redirect_to root_path, notice: 'Logout realizado com sucesso'
    end
  end

  def failure
    error_message = params[:message] || 'Falha na autenticação'

    if request.xhr? || request.format.json?
      render json: {
        success: false,
        error: error_message
      }, status: :unauthorized
    else
      redirect_to root_path, alert: "Erro de autenticação: #{error_message}"
    end
  end
end