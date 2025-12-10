# Simple serializer implementation since we don't have fast_jsonapi
class ApplicationSerializer
  def initialize(object, options = {})
    @object = object
    @options = options
  end

  def serializable_hash
    if @object.is_a?(Array)
      @object.map { |obj| serialize_single(obj) }
    else
      serialize_single(@object)
    end
  end

  def as_json(*args)
    serializable_hash
  end

  def to_json(*args)
    serializable_hash.to_json
  end

  private

  def serialize_single(obj)
    case obj
    when User
      {
        id: obj.id,
        name: obj.name,
        email: obj.email,
        avatar_url: obj.avatar_url,
        active: obj.active,
        last_login_at: obj.last_login_at&.iso8601,
        has_google_oauth: obj.has_google_oauth?,
        login_provider: obj.identities.first&.provider,
        created_at: obj.created_at&.iso8601,
        updated_at: obj.updated_at&.iso8601
      }
    else
      obj.attributes
    end
  end
end

# Simple UserSerializer implementation
class UserSerializer < ApplicationSerializer
  def initialize(user, options = {})
    super(user, options)
  end
end