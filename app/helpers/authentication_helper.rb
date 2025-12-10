module AuthenticationHelper
  def current_user
    @current_user ||= User.find(session[:user_id]) if session[:user_id]
  end

  def user_signed_in?
    current_user.present?
  end

  def auth_links
    if user_signed_in?
      link_to 'Logout', logout_path, method: :delete, class: 'btn btn-danger'
    else
      link_to 'Login com Google', '/auth/google_oauth2', class: 'btn btn-primary'
    end
  end

  def user_avatar(user = current_user, size: 40)
    return image_tag 'default_avatar.png', size: "#{size}x#{size}", class: 'rounded-circle' unless user&.avatar_url

    image_tag user.avatar_url, size: "#{size}x#{size}", class: 'rounded-circle', alt: user.name
  end

  def user_name(user = current_user)
    user&.name || 'Visitante'
  end

  def login_required_content(&block)
    if user_signed_in?
      capture(&block)
    else
      content_tag :div, class: 'alert alert-warning' do
        'Você precisa estar autenticado para ver este conteúdo.'
      end
    end
  end

  def auth_token_meta_tag
    return unless user_signed_in?

    token = JWT.encode(
      { user_id: current_user.id, exp: 24.hours.from_now.to_i },
      Rails.application.secrets.secret_key_base,
      'HS256'
    )

    tag.meta(name: 'auth-token', content: token)
  end
end