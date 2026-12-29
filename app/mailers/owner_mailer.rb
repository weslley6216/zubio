class OwnerMailer < ApplicationMailer
  def welcome(tenant_id, user_id)
    tenant = Tenant.find(tenant_id)

    ActsAsTenant.with_tenant(tenant) do
      owner = User.find(user_id)

      mail(from: owner_from, to: owner.email, subject: "Sua conta no Zubio está pronta") do |format|
        format.text { render plain: welcome_body(owner) }
        format.html { render Views::Mailers::Owner::Welcome.new(owner: owner) }
      end
    end
  end

  def completed(tenant_id, user_id)
    tenant = Tenant.find(tenant_id)

    ActsAsTenant.with_tenant(tenant) do
      owner = User.find(user_id)

      mail(from: owner_from, to: owner.email, subject: "Sua página está no ar no Zubio") do |format|
        format.text { render plain: completed_body(tenant, owner) }
        format.html { render Views::Mailers::Owner::Completed.new(tenant: tenant, branding: tenant.branding_or_default, owner: owner) }
      end
    end
  end

  def password_reset(tenant_id, user_id)
    tenant = Tenant.find(tenant_id)

    ActsAsTenant.with_tenant(tenant) do
      owner = User.find(user_id)
      token = owner.issue_password_reset_token!

      mail(from: owner_from, to: owner.email, subject: "Recuperação de senha no Zubio") do |format|
        format.text { render plain: password_reset_body(tenant, owner, token) }
        format.html do
          render Views::Mailers::Owner::PasswordReset.new(tenant: tenant, branding: tenant.branding_or_default, owner: owner, token: token)
        end
      end
    end
  end

  def new_appointment(tenant_id, appointment_id)
    tenant = Tenant.find(tenant_id)

    ActsAsTenant.with_tenant(tenant) do
      appointment = Appointment.find(appointment_id)
      owner = User.owner.first

      mail(from: owner_from, to: owner.email, subject: new_appointment_subject(appointment)) do |format|
        format.text { render plain: new_appointment_body(tenant, owner, appointment) }
        format.html { render Views::Mailers::Owner::NewAppointment.new(tenant: tenant, branding: tenant.branding_or_default, owner: owner, appointment: appointment) }
      end
    end
  end

  def login_links(email)
    targets = User.login_targets_for(email)
    return if targets.empty?

    mail(from: owner_from, to: email, subject: "Seus acessos no Zubio") do |format|
      format.text { render plain: login_links_body(targets) }
      format.html { render Views::Mailers::Owner::LoginLinks.new(targets: targets, email: email) }
    end
  end

  private

  def owner_from = email_address_with_name(self.class.default_params[:from], "Zubio")

  def new_appointment_subject(appointment)
    "Novo agendamento: #{appointment.client.first_name}, #{Appointment::Labels.new(appointment).subject_when}"
  end

  def login_links_body(targets)
    links = targets.map { |target| login_link_line(target) }.join("\n")

    <<~TEXT
      Olá!

      Encontramos estas contas para o seu e-mail. Entre pelo link do seu estabelecimento:

      #{links}
    TEXT
  end

  def login_link_line(target)
    tenant = target.tenant
    label = tenant.name.presence || tenant.canonical_host

    "- #{label}: #{owner_login_url(host: tenant.canonical_host, token: target.login_link_token, email: target.email)}"
  end

  def welcome_body(owner)
    <<~TEXT
      Olá, #{owner.name}!

      Sua conta no Zubio está criada. Quando quiser voltar e continuar de onde parou, é por este link:

      #{new_login_link_url(host: Tenant::PLATFORM_HOST, email: owner.email)}
    TEXT
  end

  def completed_body(tenant, owner)
    <<~TEXT
      Olá, #{owner.name}!

      A página de #{tenant.name} está no ar. O endereço é:

      https://#{tenant.canonical_host}

      Mande esse link pra quem você quiser: é por ele que seus clientes marcam horário.
    TEXT
  end

  def new_appointment_body(tenant, owner, appointment)
    client = appointment.client

    <<~TEXT
      Olá, #{owner.name}!

      Você tem um novo agendamento:

      - Serviço: #{appointment.service.name}
      - Quando: #{appointment.starts_at.strftime("%d/%m/%Y")} às #{appointment.starts_at.strftime("%H:%M")}
      - Cliente: #{client.name}
      - Telefone: #{client.phone_display}

      Veja no painel do seu estabelecimento:

      #{owner_appointment_url(appointment, host: tenant.canonical_host)}
    TEXT
  end

  def password_reset_body(tenant, owner, token)
    <<~TEXT
      Olá, #{owner.name}!

      Recebemos um pedido para trocar a senha da sua conta no Zubio. Para escolher uma senha nova, abra este link em até 2 horas:

      #{edit_owner_password_reset_url(host: tenant.canonical_host, token: token)}

      Se você pediu mais de uma vez, só o link mais recente funciona. Se não foi você, ignore este e-mail: sua senha continua a mesma.
    TEXT
  end
end
