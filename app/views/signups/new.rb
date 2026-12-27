class Views::Signups::New < Views::Base
  include Components::Owner::AuthStyles

  SUBTITLE = "Depois você escolhe as cores, o nome e os serviços da sua página.".freeze
  ENTER_LEAD = "Já tem conta? ".freeze
  ENTER_LABEL = "Entrar".freeze
  ENTER_CLASS = "text-center text-[13px] leading-[normal] text-ink-muted".freeze
  ENTER_LINK_CLASS = "#{Components::Owner::AuthFrame::FOOTER_LINK_CLASS} relative after:absolute after:-inset-x-2 after:-inset-y-3.5".freeze

  def initialize(user:, branding:)
    @user = user
    @branding = branding
  end

  def view_template
    render Views::Layouts::Application.new(title: "Criar conta · Zubio", branding: @branding, flash_in_content: true) do
      render Components::Owner::AuthFrame.new(tenant: nil, branding: @branding, title: "Criar sua conta", subtitle: SUBTITLE, platform: true, emblem: :none) do
        div(class: CARD_CLASS, data: { surface: true }) do
          form_with(url: signup_path, method: :post, class: "contents", html: { novalidate: true }, data: {
            turbo: false, controller: "submit-lock field-errors", submit_lock_label_value: "Criando sua página…",
            action: SUBMIT_LOCK_ACTIONS
          }) do |form|
            render_name_field(form)
            render_email_field(form)
            render Components::Owner::PasswordField.new(
              label: "Senha", name: "user[password]", minlength: User::MINIMUM_PASSWORD_LENGTH,
              hint: "Mínimo de #{User::MINIMUM_PASSWORD_LENGTH} caracteres", errors: @user.errors[:password]
            )
            form.button "Criar conta", class: SUBMIT_CLASS, data: { submit_lock_target: "button" }
          end
        end
        p(class: ENTER_CLASS) do
          plain ENTER_LEAD
          a(href: new_login_link_path, class: ENTER_LINK_CLASS) { ENTER_LABEL }
        end
      end
    end
  end

  private

  def render_name_field(form)
    div(class: FIELD_CLASS) do
      form.label :user_name, "Seu nome", class: LABEL_CLASS
      form.text_field :user_name, name: "user[name]", value: @user.name, required: true, class: EMAIL_CONTROL_CLASS,
        aria: { invalid: ("true" if @user.errors[:name].any?), describedby: ("user_name_error" if @user.errors[:name].any?) }
      render Components::Form::Errors.new(messages: @user.errors[:name], id: "user_name_error", stacked: true)
    end
  end

  def render_email_field(form)
    div(class: FIELD_CLASS) do
      form.label :user_email, "E-mail", class: LABEL_CLASS
      form.email_field :user_email, name: "user[email]", value: @user.email, required: true, class: [ EMAIL_CONTROL_CLASS, "autofill-surface" ],
        aria: { invalid: ("true" if @user.errors[:email].any?), describedby: ("user_email_error" if @user.errors[:email].any?) }
      render Components::Form::Errors.new(messages: @user.errors[:email], id: "user_email_error", stacked: true)
    end
  end
end
