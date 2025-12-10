require 'test_helper'

class SessionsControllerTest < ActionDispatch::IntegrationTest
  def setup
    @user = users(:one)
  end

  test "should get new" do
    get login_path
    assert_redirected_to '/auth/google_oauth2'
  end

  test "should handle logout" do
    sign_in(@user)
    delete logout_path

    assert_redirected_to root_path
    assert_not session[:user_id]
  end

  test "should handle AJAX logout" do
    sign_in(@user)
    delete logout_path, headers: { 'X-Requested-With' => 'XMLHttpRequest' }

    assert_response :success
    json_response = JSON.parse(response.body)
    assert json_response['success']
    assert_equal 'Logout realizado com sucesso', json_response['message']
    assert_not session[:user_id]
  end

  test "should handle logout with JSON format" do
    sign_in(@user)
    delete logout_path, as: :json

    assert_response :success
    json_response = JSON.parse(response.body)
    assert json_response['success']
    assert_not session[:user_id]
  end

  test "should handle failure" do
    get failure_session_path, params: { message: 'Authentication failed' }

    assert_redirected_to root_path
    follow_redirect!
    assert_match /Erro de autenticação: Authentication failed/, flash[:alert]
  end

  test "should handle AJAX failure" do
    get failure_session_path, params: { message: 'Authentication failed' }, headers: { 'X-Requested-With' => 'XMLHttpRequest' }

    assert_response :unauthorized
    json_response = JSON.parse(response.body)
    assert_not json_response['success']
    assert_equal 'Authentication failed', json_response['error']
  end

  test "should handle failure with JSON format" do
    get failure_session_path, params: { message: 'Authentication failed' }, as: :json

    assert_response :unauthorized
    json_response = JSON.parse(response.body)
    assert_not json_response['success']
    assert_equal 'Authentication failed', json_response['error']
  end

  private

  def sign_in(user)
    session[:user_id] = user.id
  end
end