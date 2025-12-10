class UserSerializer
  def initialize(user, options = {})
    @user = user
    @options = options
  end

  def as_json(*args)
    {
      id: @user.id,
      name: @user.name,
      email: @user.email,
      avatar_url: @user.avatar_url,
      active: @user.active,
      last_login_at: @user.last_login_at&.iso8601,
      has_google_oauth: @user.has_google_oauth?,
      login_provider: @user.identities.first&.provider,
      created_at: @user.created_at&.iso8601,
      updated_at: @user.updated_at&.iso8601
    }
  end
end