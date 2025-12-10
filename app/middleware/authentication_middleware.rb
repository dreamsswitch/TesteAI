class AuthenticationMiddleware
  def initialize(app)
    @app = app
  end

  def call(env)
    request = ActionDispatch::Request.new(env)

    # Skip authentication for certain paths
    if skip_authentication?(request.path)
      return @app.call(env)
    end

    # Check for session authentication
    if user_id = request.session[:user_id]
      user = User.find_by(id: user_id)
      if user&.active?
        env['current_user'] = user
        return @app.call(env)
      end
    end

    # Check for token authentication for API requests
    if api_request?(request.path)
      if user = authenticate_from_token(request)
        env['current_user'] = user
        return @app.call(env)
      else
        return unauthorized_response
      end
    end

    # For web requests without authentication, let the application handle it
    @app.call(env)
  end

  private

  def skip_authentication?(path)
    skipped_paths = [
      '/auth/google_oauth2',
      '/auth/failure',
      '/up',
      '/login',
      '/logout'
    ]

    skipped_paths.any? { |skip_path| path.start_with?(skip_path) }
  end

  def api_request?(path)
    path.start_with?('/api/')
  end

  def authenticate_from_token(request)
    auth_header = request.headers['Authorization']
    return nil unless auth_header&.start_with?('Bearer ')

    token = auth_header.split(' ').last
    return nil unless token

    begin
      decoded = JWT.decode(token, Rails.application.secrets.secret_key_base, true, { algorithm: 'HS256' })
      user_id = decoded[0]['user_id']
      User.find_by(id: user_id)&.tap do |user|
        return nil unless user.active?
      end
    rescue JWT::ExpiredSignature, JWT::VerificationError, JWT::DecodeError
      nil
    end
  end

  def unauthorized_response
    [
      401,
      { 'Content-Type' => 'application/json' },
      [{ error: 'Não autorizado' }.to_json]
    ]
  end
end