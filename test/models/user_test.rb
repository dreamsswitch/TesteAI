require 'test_helper'

class UserTest < ActiveSupport::TestCase
  def setup
    @user = User.new(
      name: 'Test User',
      email: 'test@example.com',
      avatar_url: 'https://example.com/avatar.jpg'
    )
  end

  test "should be valid" do
    assert @user.valid?
  end

  test "name should be present" do
    @user.name = ''
    assert_not @user.valid?
    assert_includes @user.errors[:name], "can't be blank"
  end

  test "email should be present" do
    @user.email = ''
    assert_not @user.valid?
    assert_includes @user.errors[:email], "can't be blank"
  end

  test "email should be unique" do
    @user.save!
    duplicate_user = @user.dup
    assert_not duplicate_user.valid?
    assert_includes duplicate_user.errors[:email], "has already been taken"
  end

  test "email should be case insensitive unique" do
    @user.save!
    duplicate_user = User.new(
      name: 'Duplicate User',
      email: @user.email.upcase
    )
    assert_not duplicate_user.valid?
  end

  test "email should be valid format" do
    valid_emails = %w[user@example.com USER@foo.COM A_US-ER@foo.bar.org
                     first.last@foo.jp alice+bob@baz.cn]
    valid_emails.each do |valid_email|
      @user.email = valid_email
      assert @user.valid?, "#{valid_email} should be valid"
    end
  end

  test "email should reject invalid formats" do
    invalid_emails = %w[user@example,com user_at_foo.org user.name@example.
                           foo@bar_baz.com foo@bar+baz.com foo@bar..com]
    invalid_emails.each do |invalid_email|
      @user.email = invalid_email
      assert_not @user.valid?, "#{invalid_email} should be invalid"
      assert_includes @user.errors[:email], "is invalid"
    end
  end

  test "email should be downcased before save" do
    mixed_email = 'Test@Example.COM'
    @user.email = mixed_email
    @user.save!
    assert_equal mixed_email.downcase, @user.reload.email
  end

  test "active should default to true" do
    @user.save!
    assert @user.active?
  end

  test "last_login_at should be nil by default" do
    @user.save!
    assert_nil @user.last_login_at
  end

  test "should have many identities" do
    assert_respond_to @user, :identities
  end

  test "identities should be destroyed when user is destroyed" do
    @user.save!
    @user.identities.create!(
      provider: 'google_oauth2',
      uid: '123456',
      token: 'access_token'
    )

    assert_difference 'Identity.count', -1 do
      @user.destroy
    end
  end

  test "google_identity should return google oauth identity" do
    @user.save!
    google_identity = @user.identities.create!(
      provider: 'google_oauth2',
      uid: '123456',
      token: 'access_token'
    )

    assert_equal google_identity, @user.google_identity
  end

  test "has_google_oauth? should return true when google identity exists" do
    @user.save!
    @user.identities.create!(
      provider: 'google_oauth2',
      uid: '123456',
      token: 'access_token'
    )

    assert @user.has_google_oauth?
  end

  test "has_google_oauth? should return false when no google identity exists" do
    assert_not @user.has_google_oauth?
  end

  test "from_omniauth should create user from auth hash" do
    auth_hash = OmniAuth::AuthHash.new(
      provider: 'google_oauth2',
      uid: '123456',
      info: {
        name: 'Google User',
        email: 'google@example.com',
        image: 'https://google.com/avatar.jpg'
      },
      credentials: {
        token: 'access_token',
        refresh_token: 'refresh_token',
        expires_at: Time.now.to_i + 3600
      }
    )

    user = User.from_omniauth(auth_hash)

    assert user.persisted?
    assert_equal 'Google User', user.name
    assert_equal 'google@example.com', user.email
    assert_equal 'https://google.com/avatar.jpg', user.avatar_url
    assert_not_nil user.last_login_at
  end

  test "from_omniauth should update existing user" do
    @user.save!
    original_updated_at = @user.updated_at

    auth_hash = OmniAuth::AuthHash.new(
      provider: 'google_oauth2',
      uid: '123456',
      info: {
        name: 'Updated Name',
        email: @user.email,
        image: 'https://new-avatar.jpg'
      }
    )

    @user.identities.create!(
      provider: 'google_oauth2',
      uid: '123456',
      token: 'old_token'
    )

    user = User.from_omniauth(auth_hash)

    assert_equal @user.id, user.id
    assert_equal 'Updated Name', user.name
    assert_equal 'https://new-avatar.jpg', user.avatar_url
    assert user.updated_at > original_updated_at
  end
end