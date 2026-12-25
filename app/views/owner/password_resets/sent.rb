class Views::Owner::PasswordResets::Sent < Views::Base
  CONFIRMATION = "Se houver uma conta com esse e-mail neste estabelecimento, enviamos o link para escolher uma nova senha.".freeze
  BOX_CLASS = "flex flex-col gap-0.5 rounded-xl border border-line bg-surface px-4 py-3.5".freeze
  BOX_LABEL_CLASS = "text-[12px] leading-[normal] text-ink-muted".freeze
  BOX_EMAIL_CLASS = "wrap-anywhere text-[14px] leading-[normal] font-bold text-ink".freeze
  HINT_CLASS = "text-center text-[13px] leading-[1.55] text-ink-muted".freeze
  RESEND_CLASS = "min-h-[46px] w-full rounded-[10px] border border-line-strong bg-surface text-[14px] leading-[normal] font-bold text-ink".freeze
  RESEND_HINT = "O link vale por 2 horas. Não chegou? Olhe o spam ou".freeze

  def initialize(tenant:, branding:, email:)
    @tenant = tenant
    @branding = branding
    @email = email
  end

  def view_template
    render Views::Layouts::Application.new(title: "Confira seu e-mail · Zubio", branding: @branding, owner_app: true, flash_in_content: true) do
      render Components::Owner::AuthFrame.new(tenant: @tenant, branding: @branding, title: "Confira seu e-mail", subtitle: CONFIRMATION, emblem: :mail, back: true) do
        div(class: BOX_CLASS) do
          span(class: BOX_LABEL_CLASS) { "Enviado para" }
          span(class: BOX_EMAIL_CLASS) { @email }
        end
        span(class: HINT_CLASS) { RESEND_HINT }
        form_with(url: owner_password_reset_path, method: :post, class: "contents") do |form|
          form.hidden_field :email, value: @email
          form.button "Enviar de novo", class: RESEND_CLASS
        end
      end
    end
  end
end
