class Views::LoginLinks::Sent < Views::Base
  include Components::Owner::AuthStyles

  CONFIRMATION = "Se houver uma conta com esse e-mail, enviamos os links de acesso.".freeze
  HINT = "Cada link abre a tela de entrar do estabelecimento, com o e-mail já preenchido.".freeze

  def initialize(branding:, email:)
    @branding = branding
    @email = email
  end

  def view_template
    render Views::Layouts::Application.new(title: "Confira seu e-mail · Zubio", branding: @branding, flash_in_content: true) do
      render Components::Owner::AuthFrame.new(tenant: nil, branding: @branding, title: "Confira seu e-mail", subtitle: CONFIRMATION, emblem: :mail, platform: true) do
        div(class: BOX_CLASS) do
          span(class: BOX_LABEL_CLASS) { "Enviado para" }
          span(class: BOX_EMAIL_CLASS) { @email }
        end
        span(class: HINT_CLASS) { HINT }
      end
    end
  end
end
