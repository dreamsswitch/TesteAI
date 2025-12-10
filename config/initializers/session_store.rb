Rails.application.config.session_store :cookie_store, {
  key: '_scalador_session',
  secure: Rails.env.production?,
  httponly: true,
  same_site: :strict,
  expire_after: 30.days
}

# Set session secret key
Rails.application.config.secret_key_base = ENV['SESSION_SECRET'] || Rails.application.secrets.secret_key_base