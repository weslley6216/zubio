class Views::Owner::PasswordResets::Edit < Views::Base
  include Components::Owner::AuthStyles

  SAVE_HINT_CLASS = "text-center text-[12px] leading-[1.5] text-ink-muted".freeze
  SAVE_HINT = "Ao salvar, você já entra no painel.".freeze

  def initialize(tenant:, branding:, user:, token:)
    @tenant = tenant
    @branding = branding
    @user = user
    @token = token
  end

  def view_template
    render Views::Layouts::Application.new(title: "Nova senha · Zubio", branding: @branding, owner_app: true, flash_in_content: true) do
      render Components::Owner::AuthFrame.new(tenant: @tenant, branding: @branding, title: "Escolher nova senha", subtitle: @tenant.name) do
        div(class: CARD_CLASS, data: { surface: true }) do
          form_with(url: owner_password_reset_path, method: :patch, class: "contents", html: { novalidate: true },
            data: { controller: "field-errors" }) do |form|
            form.hidden_field :token, value: @token
            render Components::Owner::PasswordField.new(label: "Nova senha", minlength: User::MINIMUM_PASSWORD_LENGTH,
              hint: "Mínimo de #{User::MINIMUM_PASSWORD_LENGTH} caracteres", errors: @user.errors[:password])
            form.button "Salvar nova senha", class: SUBMIT_CLASS
          end
          span(class: SAVE_HINT_CLASS) { SAVE_HINT }
        end
      end
    end
  end
end
