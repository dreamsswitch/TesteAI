class User < ApplicationRecord
  include OauthTokenManager

  has_many :identities, dependent: :destroy

  validates :name, presence: true
  validates :email, presence: true, uniqueness: { case_sensitive: false }, format: { with: URI::MailTo::EMAIL_REGEXP }

  before_save :downcase_email

  # Find or create user from OAuth auth hash
  def self.from_omniauth(auth_hash)
    identity = Identity.find_from_omniauth(auth_hash)

    if identity&.user
      # Update existing identity and user
      identity.update_from_omniauth(auth_hash)
      user = identity.user
      user.update_from_omniauth(auth_hash)
      user
    else
      # Create new user and identity
      user = create_from_omniauth(auth_hash)
      user.create_identity_from_omniauth(auth_hash)
      user
    end
  end

  def update_from_omniauth(auth_hash)
    update!(
      name: auth_hash.info.name,
      email: auth_hash.info.email,
      avatar_url: auth_hash.info.image,
      last_login_at: Time.current
    )
  end

  def create_identity_from_omniauth(auth_hash)
    identities.create!(
      provider: auth_hash.provider,
      uid: auth_hash.uid,
      token: auth_hash.credentials.token,
      refresh_token: auth_hash.credentials.refresh_token,
      token_expires_at: auth_hash.credentials.expires_at ? Time.at(auth_hash.credentials.expires_at) : nil,
      raw_info: auth_hash.extra.raw_info
    )
  end

  def google_identity
    identities.where(provider: 'google_oauth2').first
  end

  def has_google_oauth?
    google_identity.present?
  end

  def active?
    active
  end

  private

  def downcase_email
    self.email = email.downcase if email.present?
  end

  def self.create_from_omniauth(auth_hash)
    create!(
      name: auth_hash.info.name,
      email: auth_hash.info.email,
      avatar_url: auth_hash.info.image,
      last_login_at: Time.current
    )
  end
end