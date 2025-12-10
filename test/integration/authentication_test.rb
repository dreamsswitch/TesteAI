require 'test_helper'

class AuthenticationTest < ActionDispatch::IntegrationTest
  def setup
    @user = users(:one)
  end

  test "should redirect to login when not authenticated" do
    get '/'

    assert_redirected_to login_path
  end

  test "should allow access after login" do
    sign_in(@user)
    get '/'

    assert_response :success
  end

  test "should handle OAuth callback successfully" do
    auth_hash = OmniAuth::AuthHash.new(
      provider: 'google_oauth2',
      uid: '123456',
      info: {
        name: 'Test User',
        email: 'test@example.com',
        image: 'https://example.com/avatar.jpg'
      },
      credentials: {
        token: 'access_token',
        refresh_token: 'refresh_token',
        expires_at: Time.now.to_i + 3600
      }
    )

    request.env['omniauth.auth'] = auth_hash

    get '/auth/google_oauth2/callback'

    follow_redirect!
    assert_match /login_success=true/, response.body
    assert session[:user_id]
  end

  test "should handle OAuth failure" do
    get '/auth/failure', params: { message: 'Invalid credentials' }

    assert_redirected_to "#{ENV['FRONTEND_URL'] || 'http://localhost:3000'}?error=Invalid+credentials"
    assert_nil session[:user_id]
  end

  test "should create new user on first OAuth login" do
    initial_user_count = User.count

    auth_hash = OmniAuth::AuthHash.new(
      provider: 'google_oauth2',
      uid: 'new_user',
      info: {
        name: 'New User',
        email: 'newuser@example.com',
        image: 'https://example.com/avatar.jpg'
      },
      credentials: {
        token: 'access_token'
      }
    )

    request.env['omniauth.auth'] = auth_hash

    post '/auth/google_oauth2/callback'

    assert_equal User.count, initial_user_count + 1

    new_user = User.find_by(email: 'newuser@example.com')
    assert_not_nil new_user
    assert_equal 'New User', new_user.name
    assert_equal 'newuser@example.com', new_user.email
    assert new_user.has_google_oauth?
  end

  test "should handle JSON API current user endpoint" do
    sign_in(@user)
    get '/api/v1/auth/current', as: :json

    assert_response :success
    json_response = JSON.parse(response.body)
    assert json_response['success']
    assert_equal @user.id, json_response['user']['id']
    assert_equal @user.name, json_response['user']['name']
    assert_equal @user.email, json_response['user']['email']
  end

  test "should handle JSON API current user endpoint when not authenticated" do
    get '/api/v1/auth/current', as: :json

    assert_response :unauthorized
    json_response = JSON.parse(response.body)
    assert_not json_response['success']
    assert_equal 'Usuário não autenticado', json_response['error']
  end

  test "should handle JSON API logout endpoint" do
    sign_in(@user)
    post '/api/v1/auth/logout', as: :json

    assert_response :success
    json_response = JSON.parse(response.body)
    assert json_response['success']
    assert_equal 'Logout realizado com sucesso', json_response['message']
  end

  test "should handle JWT token authentication" do
    # Simulate JWT token in Authorization header
    token = generate_jwt_token(@user)
    get '/api/v1/auth/current', headers: { 'Authorization' => "Bearer #{token}" }, as: :json

    assert_response :success
    json_response = JSON.parse(response.body)
    assert json_response['success']
  end

  test "should reject invalid JWT token" do
    get '/api/v1/auth/current', headers: { 'Authorization' => 'Bearer invalid_token' }, as: :json

    assert_response :unauthorized
  end

  private

  def sign_in(user)
    session[:user_id] = user.id
  end

  def generate_jwt_token(user)
    payload = { user_id: user.id, exp: 24.hours.from_now.to_i }
    JWT.encode(payload, Rails.application.secrets.secret_key_base, 'HS256')
  end
end