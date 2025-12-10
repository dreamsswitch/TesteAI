class Identity < ApplicationRecord
  belongs_to :user
  validates :provider, presence: true
  validates :uid, presence: true
  validates :provider, uniqueness: { scope: :uid }

  # Find identity from OAuth auth hash
  def self.find_from_omniauth(auth_hash)
    where(provider: auth_hash.provider, uid: auth_hash.uid).first
  end

  # Update identity from OAuth auth hash
  def update_from_omniauth(auth_hash)
    update!(
      token: auth_hash.credentials.token,
      refresh_token: auth_hash.credentials.refresh_token,
      token_expires_at: auth_hash.credentials.expires_at ? Time.at(auth_hash.credentials.expires_at) : nil,
      raw_info: auth_hash.extra.raw_info
    )
  end

  # Check if token is expired
  def token_expired?
    return false unless token_expires_at
    token_expires_at <= Time.current
  end

  # Check if token needs refresh
  def token_needs_refresh?
    token_expired? && refresh_token.present?
  end

  # Get access token (refresh if necessary)
  def access_token
    if token_needs_refresh?
      refresh_access_token!
    else
      token
    end
  end

  # Refresh the access token (placeholder - would need OAuth client)
  def refresh_access_token!
    # This would implement OAuth token refresh logic
    # For now, return the current token
    token
  end
end