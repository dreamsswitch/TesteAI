Rails.application.config.middleware.use OmniAuth::Builder do
  provider :google_oauth2, ENV['GOOGLE_CLIENT_ID'], ENV['GOOGLE_CLIENT_SECRET'], {
    scope: 'email, profile',
    prompt: 'select_account',
    image_aspect_ratio: 'square',
    image_size: 50,
    skip_jwt: true,
    name: 'google'
  }
end

# Configure OmniAuth failure handling
OmniAuth.config.on_failure = Proc.new do |env|
  SessionsController.action(:failure).call(env)
end

# For development, you might want to disable SSL verification
# WARNING: This is insecure and should NOT be used in production
if Rails.env.development?
  OpenSSL::SSL::VERIFY_PEER = OpenSSL::SSL::VERIFY_NONE
end