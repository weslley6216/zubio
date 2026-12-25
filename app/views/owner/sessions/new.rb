class Views::Owner::Sessions::New < Views::Base
  include Components::Owner::AuthStyles

  FORGOT_LABEL = "Esqueci minha senha".freeze
  FORGOT_CLASS = "self-center p-1.5 text-[14px] leading-[normal] font-bold text-(--theme-accent-ink)".freeze

  def initialize(tenant:, branding:, email: nil)
    @tenant = tenant
    @branding = branding
    @email = email
  end

  def view_template
    render Views::Layouts::Application.new(title: "Entrar · Zubio", branding: @branding, owner_app: true, flash_in_content: true) do
      render Components::Owner::AuthFrame.new(tenant: @tenant, branding: @branding, title: "Entrar no painel", subtitle: @tenant.name, footer: true) do
        div(class: CARD_CLASS, data: { surface: true }) do
          form_with(url: owner_session_path, method: :post, class: "contents") do |form|
            div(class: FIELD_CLASS) do
              form.label :email, "E-mail", class: LABEL_CLASS
              form.email_field :email, value: @email, required: true, class: EMAIL_CONTROL_CLASS
            end
            render Components::Owner::PasswordField.new(label: "Senha")
            form.button "Entrar", class: SUBMIT_CLASS
          end
          a(href: new_owner_password_reset_path, class: FORGOT_CLASS) { FORGOT_LABEL }
        end
      end
    end
  end
end
