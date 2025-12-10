module Api
  module V1
    class AuthController < ApplicationController
      include Authenticable

      before_action :authenticate_user!, only: [:logout]

      def current
        if current_user
          render json: {
            success: true,
            user: UserSerializer.new(current_user).as_json,
            auth_token: generate_auth_token(current_user)
          }
        else
          render json: {
            success: false,
            error: 'Usuário não autenticado'
          }, status: :unauthorized
        end
      end

      def logout
        if sign_out
          render json: {
            success: true,
            message: 'Logout realizado com sucesso'
          }
        else
          render json: {
            success: false,
            error: 'Erro ao realizar logout'
          }, status: :unprocessable_entity
        end
      end

      private

      def sign_out
        session.destroy
        @current_user = nil
        true
      rescue => e
        Rails.logger.error "Logout error: #{e.message}"
        false
      end
    end
  end
end