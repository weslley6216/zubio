module OwnerSession
  LOGIN_LEFT = "document.readyState === 'complete' && !document.querySelector('form input[type=password][name=password]')".freeze

  def sign_in_owner(owner)
    visit "http://#{owner.tenant.subdomain}.zubio.com.br#{new_owner_session_path}"
    fill_in "E-mail", with: owner.email
    fill_in "Senha", with: owner.password
    click_on "Entrar"
    wait_until { login_left? }
  rescue Timeout::Error
    raise "owner #{owner.email} did not get past the login form"
  end

  private

  def login_left?
    return page.has_no_field?("Senha") if page.driver.is_a?(Capybara::RackTest::Driver)

    page.evaluate_script(LOGIN_LEFT)
  end
end

module OwnerRequestSession
  def sign_in_owner(owner)
    host! "#{owner.tenant.subdomain}.zubio.com.br"
    post owner_session_path, params: { email: owner.email, password: owner.password }
  end
end

RSpec.configure do |config|
  config.include OwnerSession, type: :system
  config.include OwnerRequestSession, type: :request
end
