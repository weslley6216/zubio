class Views::LoginLinks::New < Views::Base
  include Components::Owner::AuthStyles

  HINT = "Informe o e-mail da sua conta. Enviamos o link de acesso de cada estabelecimento em que você é dono.".freeze

  def initialize(branding:, email: nil)
    @branding = branding
    @email = email
  end

  def view_template
    render Views::Layouts::Application.new(title: "Entrar · Zubio", branding: @branding, flash_in_content: true) do
      render Components::Owner::AuthFrame.new(tenant: nil, branding: @branding, title: "Entrar", subtitle: HINT, emblem: :platform, platform: true) do
        div(class: CARD_CLASS, data: { surface: true }) do
          form_with(url: login_link_path, method: :post, class: "contents") do |form|
            div(class: FIELD_CLASS) do
              form.label :email, "E-mail", class: LABEL_CLASS
              form.email_field :email, value: @email, required: true, class: BRAND_EMAIL_CONTROL_CLASS
            end
            form.button "Enviar o link de acesso", class: SUBMIT_CLASS
          end
        end
      end
    end
  end
end
