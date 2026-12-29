class User < ApplicationRecord
  acts_as_tenant(:tenant)
  has_secure_password reset_token: false
  has_one :professional, dependent: nil
  has_many :sessions, dependent: :destroy

  MINIMUM_PASSWORD_LENGTH = 8

  HANDOFF_PURPOSE = :owner_handoff
  HANDOFF_WINDOW = 2.minutes

  generates_token_for HANDOFF_PURPOSE, expires_in: HANDOFF_WINDOW do
    [ password_salt&.last(10), handoff_generation ]
  end

  def self.find_by_handoff_token(token) = find_by_token_for(HANDOFF_PURPOSE, token)

  def handoff_token = generate_token_for(HANDOFF_PURPOSE)

  def consume_handoff_token! = increment!(:handoff_generation)

  LOGIN_LINK_PURPOSE = :owner_login_link
  LOGIN_LINK_WINDOW = 30.minutes

  generates_token_for LOGIN_LINK_PURPOSE, expires_in: LOGIN_LINK_WINDOW do
    [ password_salt&.last(10) ]
  end

  def self.find_by_login_link_token(token) = find_by_token_for(LOGIN_LINK_PURPOSE, token)

  def login_link_token = generate_token_for(LOGIN_LINK_PURPOSE)

  PASSWORD_RESET_PURPOSE = :password_reset
  PASSWORD_RESET_WINDOW = 2.hours

  generates_token_for PASSWORD_RESET_PURPOSE, expires_in: PASSWORD_RESET_WINDOW do
    [ password_salt&.last(10), password_reset_generation ]
  end

  def self.find_by_password_reset_token(token) = find_by_token_for(PASSWORD_RESET_PURPOSE, token)

  def issue_password_reset_token!
    increment!(:password_reset_generation)
    generate_token_for(PASSWORD_RESET_PURPOSE)
  end

  def reset_password(new_password)
    transaction do
      updated = update(password: new_password.presence)
      sessions.destroy_all if updated
      updated
    end
  end

  def self.login_targets_for(email)
    ActsAsTenant.without_tenant do
      owner.where(email: email).joins(:tenant).merge(Tenant.active).preload(tenant: { branding: { logo_attachment: :blob } }).to_a
    end
  end

  enum :role, { owner: "owner", admin: "admin", professional: "professional" }

  validates :email, presence: true, format: { with: URI::MailTo::EMAIL_REGEXP, allow_blank: true }
  validates_uniqueness_to_tenant :email
  validates :name, presence: true
  validates :role, presence: true
  validates :password, length: { minimum: MINIMUM_PASSWORD_LENGTH }, allow_nil: true
end
