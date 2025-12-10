# Rate limiting configuration for authentication endpoints
Rails.application.configure do
  # Rate limit authentication attempts
  if defined?(Rack::Attack)
    # Throttle requests to authentication endpoints by IP address
    Rack::Attack.throttle('auth/ip', limit: 5, period: 1.minute) do |req|
      if req.path.start_with?('/auth/') || req.path.include?('/login') || req.path.include?('/logout')
        req.ip
      end
    end

    # Throttle requests to API authentication endpoints
    Rack::Attack.throttle('api/auth/ip', limit: 10, period: 1.minute) do |req|
      if req.path.start_with?('/api/v1/auth')
        req.ip
      end
    end

    # Throttle login attempts by email address
    Rack::Attack.throttle('login/email', limit: 5, period: 5.minutes) do |req|
      if req.path == '/api/v1/auth/current' && req.post?
        req.params.dig('user', 'email')&.downcase
      end
    end

    # Custom responses for throttled requests
    Rack::Attack.throttled_response = lambda do |env|
      # Using 503 because it may make attacker think that they have DOSed the site
      [503, {}, ['Service temporarily unavailable']]
    end
  end

  # Add rack-attack to middleware if available
  if defined?(Rack::Attack)
    config.middleware.use Rack::Attack
  end
end

# Simple rate limiting implementation using Rails.cache if Rack::Attack is not available
module SimpleRateLimiter
  def self.allowed?(identifier, limit: 5, period: 60)
    key = "rate_limit:#{identifier}:#{Time.now.to_i / period}"
    count = Rails.cache.increment(key, 1, expires_in: period)

    count <= limit
  end

  def self.reset!(identifier, period: 60)
    key_pattern = "rate_limit:#{identifier}:*"
    keys = Rails.cache.redis&.keys(key_pattern) || []
    keys.each { |key| Rails.cache.delete(key) }
  end
end