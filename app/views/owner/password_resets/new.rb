class Views::Owner::PasswordResets::New < Views::Base
  include Components::Owner::AuthStyles

  HINT = "Informe o e-mail da sua conta. Enviamos um link para você escolher uma nova senha.".freeze

  def initialize(tenant:, branding:)
    @tenant = tenant
    @branding = branding
  end

  def view_template
    render Views::Layouts::Application.new(title: "Recuperar senha · Zubio", branding: @branding, owner_app: true, flash_in_content: true) do
      render Components::Owner::AuthFrame.new(tenant: @tenant, branding: @branding, title: "Recuperar senha", subtitle: HINT, back: true) do
        div(class: CARD_CLASS, data: { surface: true }) do
          form_with(url: owner_password_reset_path, method: :post, class: "contents") do |form|
            div(class: FIELD_CLASS) do
              form.label :email, "E-mail", class: LABEL_CLASS
              form.email_field :email, required: true, class: BRAND_EMAIL_CONTROL_CLASS
            end
            form.button "Enviar o link", class: SUBMIT_CLASS
          end
        end
      end
    end
  end
end
