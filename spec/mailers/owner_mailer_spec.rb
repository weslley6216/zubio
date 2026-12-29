require "rails_helper"

RSpec.describe OwnerMailer, type: :mailer do
  describe "#welcome" do
    let(:tenant) { create(:tenant, :onboarding, subdomain: "abc123def456") }
    let(:owner) { create(:user, tenant: tenant, name: "Ana Lima", email: "ana@example.com", role: "owner") }

    it "is addressed to the owner who has just signed up" do
      mail = described_class.welcome(tenant.id, owner.id)

      expect(mail.to).to eq([ "ana@example.com" ])
    end

    it "does not name any establishment in the subject" do
      mail = described_class.welcome(tenant.id, owner.id)

      expect(mail.subject).to eq("Sua conta no Zubio está pronta")
    end

    it "comes from Zubio, never the tenant" do
      mail = described_class.welcome(tenant.id, owner.id)

      expect(mail[:from].display_names).to eq([ "Zubio" ])
      expect(mail.from).to eq([ "no-reply@zubio.com.br" ])
    end

    it "is delivered as HTML with a plain-text alternative" do
      mail = described_class.welcome(tenant.id, owner.id)

      expect(mail.mime_type).to eq("multipart/alternative")
      expect(mail.parts.map(&:mime_type)).to eq([ "text/plain", "text/html" ])
    end

    it "points back through the platform entrance, with the owner's e-mail, in both parts" do
      mail = described_class.welcome(tenant.id, owner.id)

      expect(mail.text_part.decoded).to include("zubio.com.br/login_link/new?email=ana%40example.com")
      expect(mail.html_part.decoded).to include("zubio.com.br/login_link/new?email=ana%40example.com")
    end

    it "never carries the provisional host that dies after onboarding, in either part" do
      mail = described_class.welcome(tenant.id, owner.id)

      expect(mail.text_part.decoded).not_to include("abc123def456.zubio.com.br")
      expect(mail.html_part.decoded).not_to include("abc123def456.zubio.com.br")
    end

    it "greets the owner by name in the plain-text part" do
      mail = described_class.welcome(tenant.id, owner.id)

      expect(mail.text_part.decoded).to include("Ana Lima")
    end

    it "refuses to render an owner who belongs to another tenant" do
      other_owner = create(:user, tenant: create(:tenant, subdomain: "salon-b"), role: "owner")

      expect { described_class.welcome(tenant.id, other_owner.id).message }
        .to raise_error(ActiveRecord::RecordNotFound)
    end
  end

  describe "#completed" do
    let(:tenant) { create(:tenant, subdomain: "barbearia-do-ze", name: "Barbearia do Zé") }
    let(:owner) { create(:user, tenant: tenant, name: "Ana Lima", email: "ana@example.com", role: "owner") }

    it "is addressed to the owner who just finished onboarding" do
      mail = described_class.completed(tenant.id, owner.id)

      expect(mail.to).to eq([ "ana@example.com" ])
    end

    it "announces the page is live in the subject" do
      mail = described_class.completed(tenant.id, owner.id)

      expect(mail.subject).to eq("Sua página está no ar no Zubio")
    end

    it "comes from Zubio, never the tenant" do
      mail = described_class.completed(tenant.id, owner.id)

      expect(mail[:from].display_names).to eq([ "Zubio" ])
      expect(mail.from).to eq([ "no-reply@zubio.com.br" ])
    end

    it "is delivered as HTML with a plain-text alternative" do
      mail = described_class.completed(tenant.id, owner.id)

      expect(mail.mime_type).to eq("multipart/alternative")
      expect(mail.parts.map(&:mime_type)).to eq([ "text/plain", "text/html" ])
    end

    it "carries the establishment's final address and page title in both parts" do
      mail = described_class.completed(tenant.id, owner.id)

      expect(mail.text_part.decoded).to include("barbearia-do-ze.zubio.com.br")
      expect(mail.html_part.decoded).to include("barbearia-do-ze.zubio.com.br")
      expect(mail.html_part.decoded).to include("Sua página está no ar")
    end

    it "greets the owner by name in the plain-text part" do
      mail = described_class.completed(tenant.id, owner.id)

      expect(mail.text_part.decoded).to include("Ana Lima")
    end

    it "keeps another tenant's color and name out of the HTML" do
      create(:branding, :with_background, tenant: tenant)
      other_tenant = create(:tenant, subdomain: "mary-sombrancelhas", name: "Mary Sombracelhas")
      create(:branding, tenant: other_tenant, accent_hex: "#8E4B6B")

      mail = described_class.completed(tenant.id, owner.id)

      expect(mail.html_part.decoded).to include("#F0617A")
      expect(mail.html_part.decoded).not_to include("#8E4B6B")
      expect(mail.html_part.decoded).not_to include("Mary Sombracelhas")
    end

    it "refuses to render an owner who belongs to another tenant" do
      other_owner = create(:user, tenant: create(:tenant, subdomain: "salon-b"), role: "owner")

      expect { described_class.completed(tenant.id, other_owner.id).message }
        .to raise_error(ActiveRecord::RecordNotFound)
    end
  end

  describe "#password_reset" do
    let(:tenant) { create(:tenant, subdomain: "barbearia-do-ze", name: "Barbearia do Zé") }
    let(:owner) { create(:user, tenant: tenant, name: "Ana Lima", email: "ana@example.com", role: "owner") }

    it "is addressed to the owner who asked for it" do
      mail = described_class.password_reset(tenant.id, owner.id)

      expect(mail.to).to eq([ "ana@example.com" ])
    end

    it "names the password reset in the subject" do
      mail = described_class.password_reset(tenant.id, owner.id)

      expect(mail.subject).to eq("Recuperação de senha no Zubio")
    end

    it "comes from Zubio, never the tenant" do
      mail = described_class.password_reset(tenant.id, owner.id)

      expect(mail[:from].display_names).to eq([ "Zubio" ])
      expect(mail.from).to eq([ "no-reply@zubio.com.br" ])
    end

    it "is delivered as HTML with a plain-text alternative" do
      mail = described_class.password_reset(tenant.id, owner.id)

      expect(mail.mime_type).to eq("multipart/alternative")
      expect(mail.parts.map(&:mime_type)).to eq([ "text/plain", "text/html" ])
    end

    it "carries the reset link on the establishment's host, in both parts" do
      mail = described_class.password_reset(tenant.id, owner.id)

      expect(mail.text_part.decoded).to include("barbearia-do-ze.zubio.com.br/owner/password_reset/edit?token=")
      expect(mail.html_part.decoded).to include("barbearia-do-ze.zubio.com.br/owner/password_reset/edit?token=")
    end

    it "mints a reset token that resolves back to the owner" do
      mail = described_class.password_reset(tenant.id, owner.id)

      token = CGI.unescape(mail.text_part.decoded[/token=([^&\s]+)/, 1])

      expect(ActsAsTenant.with_tenant(tenant) { User.find_by_password_reset_token(token) }).to eq(owner)
    end

    it "warns that only the latest link works, in the plain-text part" do
      mail = described_class.password_reset(tenant.id, owner.id)

      expect(mail.text_part.decoded).to include("só o link mais recente funciona")
    end

    it "greets the owner by name in the plain-text part" do
      mail = described_class.password_reset(tenant.id, owner.id)

      expect(mail.text_part.decoded).to include("Ana Lima")
    end

    it "refuses to render an owner who belongs to another tenant" do
      other_owner = create(:user, tenant: create(:tenant, subdomain: "salon-b"), role: "owner")

      expect { described_class.password_reset(tenant.id, other_owner.id).message }
        .to raise_error(ActiveRecord::RecordNotFound)
    end
  end

  describe "#new_appointment" do
    let(:tenant) { create(:tenant, subdomain: "mary-sombrancelhas", name: "Mary Sombracelhas") }
    let(:owner) { create(:user, tenant: tenant, name: "Mary Alves", email: "mary@example.com", role: "owner") }
    let(:appointment) do
      professional = create(:professional, tenant: tenant)
      service = create(:service, tenant: tenant, name: "Design de sobrancelhas")
      client = create(:client, tenant: tenant, name: "Ana Paula Souza", phone: "11987654321")
      create(:appointment, tenant: tenant, professional: professional, service: service, client: client,
        starts_at: Time.zone.local(2026, 9, 8, 9, 45))
    end

    it "is addressed to the establishment's owner" do
      owner

      mail = described_class.new_appointment(tenant.id, appointment.id)

      expect(mail.to).to eq([ "mary@example.com" ])
    end

    it "comes from Zubio, never the tenant" do
      owner

      mail = described_class.new_appointment(tenant.id, appointment.id)

      expect(mail[:from].display_names).to eq([ "Zubio" ])
      expect(mail.from).to eq([ "no-reply@zubio.com.br" ])
    end

    it "is delivered as HTML with a plain-text alternative" do
      owner

      mail = described_class.new_appointment(tenant.id, appointment.id)

      expect(mail.mime_type).to eq("multipart/alternative")
      expect(mail.parts.map(&:mime_type)).to eq([ "text/plain", "text/html" ])
    end

    it "names the client's first name and when, in the subject" do
      owner

      mail = described_class.new_appointment(tenant.id, appointment.id)

      expect(mail.subject).to eq("Novo agendamento: Ana, ter 8 set às 09:45")
    end

    it "carries the appointment's details, buttons and note, in the HTML part" do
      owner

      mail = described_class.new_appointment(tenant.id, appointment.id)
      html = mail.html_part.decoded

      expect(html).to include("Novo agendamento")
      expect(html).to include("Ana marcou pela sua página, Mary.")
      expect(html).to include("Ana Paula Souza")
      expect(html).to include("(11) 98765-4321")
      expect(html).to include("Abrir na agenda")
      expect(html).to include("Chamar no WhatsApp")
      expect(html).to include("O horário já está bloqueado na sua agenda. Para desmarcar, use o painel.")
      expect(html).to include("mary-sombrancelhas.zubio.com.br/owner/appointments/#{appointment.id}")
    end

    it "greets the owner with the formatted phone and the agenda link, in the plain-text part" do
      owner

      mail = described_class.new_appointment(tenant.id, appointment.id)
      text = mail.text_part.decoded

      expect(text).to include("Mary Alves")
      expect(text).to include("(11) 98765-4321")
      expect(text).to include("mary-sombrancelhas.zubio.com.br/owner/appointments/#{appointment.id}")
    end

    it "addresses only the appointment tenant's owner, never another tenant's" do
      ze = create(:tenant, subdomain: "barbearia-do-ze", name: "Barbearia do Zé")
      create(:user, tenant: ze, email: "ze@example.com", role: "owner")
      owner

      mail = described_class.new_appointment(tenant.id, appointment.id)

      expect(mail.to).to eq([ "mary@example.com" ])
    end

    it "cannot be built from an appointment id outside the given tenant" do
      owner
      ze = create(:tenant, subdomain: "barbearia-do-ze", name: "Barbearia do Zé")
      ze_appointment = create(:appointment, tenant: ze)

      expect { described_class.new_appointment(tenant.id, ze_appointment.id).message }
        .to raise_error(ActiveRecord::RecordNotFound)
    end

    it "keeps another establishment's color, name and owner out of the HTML" do
      ze = create(:tenant, subdomain: "barbearia-do-ze", name: "Barbearia do Zé")
      create(:branding, tenant: ze, accent_hex: "#16324A")
      create(:branding, tenant: tenant, accent_hex: "#8E4B6B")
      create(:user, tenant: ze, name: "Zélia Souza", email: "ze@example.com", role: "owner")
      owner

      mail = described_class.new_appointment(tenant.id, appointment.id)

      expect(mail.html_part.decoded).to include("#8E4B6B")
      expect(mail.html_part.decoded).to include("Ana marcou pela sua página, Mary.")
      expect(mail.html_part.decoded).not_to include("#16324A")
      expect(mail.html_part.decoded).not_to include("Barbearia do Zé")
      expect(mail.html_part.decoded).not_to include("Zélia")
    end
  end

  describe "#login_links" do
    it "comes from Zubio and is delivered as HTML with a plain-text alternative" do
      tenant = create(:tenant, subdomain: "barbearia-do-ze", name: "Barbearia do Zé")
      create(:user, tenant: tenant, email: "ze@example.com", role: "owner")

      mail = described_class.login_links("ze@example.com")

      expect(mail[:from].display_names).to eq([ "Zubio" ])
      expect(mail.mime_type).to eq("multipart/alternative")
      expect(mail.parts.map(&:mime_type)).to eq([ "text/plain", "text/html" ])
    end

    it "is addressed to the queried email" do
      tenant = create(:tenant, subdomain: "barbearia-do-ze", name: "Barbearia do Zé")
      create(:user, tenant: tenant, email: "ze@example.com", role: "owner")

      mail = described_class.login_links("ze@example.com")

      expect(mail.to).to eq([ "ze@example.com" ])
    end

    it "carries the login link on the establishment's host, with the e-mail prefilled, in both parts" do
      tenant = create(:tenant, subdomain: "barbearia-do-ze", name: "Barbearia do Zé")
      create(:user, tenant: tenant, email: "ze@example.com", role: "owner")

      mail = described_class.login_links("ze@example.com")

      expect(mail.text_part.decoded).to include("barbearia-do-ze.zubio.com.br/owner/login?")
      expect(mail.text_part.decoded).to include("email=ze%40example.com")
      expect(mail.html_part.decoded).to include("barbearia-do-ze.zubio.com.br/owner/login?")
      expect(mail.html_part.decoded).to include("email=ze%40example.com")
    end

    it "mints a login token that resolves back to the owner" do
      tenant = create(:tenant, subdomain: "barbearia-do-ze", name: "Barbearia do Zé")
      owner = create(:user, tenant: tenant, email: "ze@example.com", role: "owner")
      mail = described_class.login_links("ze@example.com")

      token = CGI.unescape(mail.text_part.decoded[/token=([^&\s]+)/, 1])

      expect(ActsAsTenant.with_tenant(tenant) { User.find_by_login_link_token(token) }).to eq(owner)
    end

    it "carries the note that the link enters the panel without a password" do
      tenant = create(:tenant, subdomain: "barbearia-do-ze", name: "Barbearia do Zé")
      create(:user, tenant: tenant, email: "ze@example.com", role: "owner")

      mail = described_class.login_links("ze@example.com")

      expect(mail.html_part.decoded).to include(Views::Mailers::Owner::LoginLinks::NOTE)
    end

    it "lists one link per establishment the address owns, in both parts" do
      first_tenant = create(:tenant, subdomain: "barbearia-do-ze", name: "Barbearia do Zé")
      second_tenant = create(:tenant, subdomain: "estudio-aurora", name: "Estúdio Aurora")
      create(:user, tenant: first_tenant, email: "ze@example.com", role: "owner")
      create(:user, tenant: second_tenant, email: "ze@example.com", role: "owner")

      mail = described_class.login_links("ze@example.com")

      expect(mail.text_part.decoded).to include("barbearia-do-ze.zubio.com.br/owner/login")
      expect(mail.text_part.decoded).to include("estudio-aurora.zubio.com.br/owner/login")
      expect(mail.html_part.decoded).to include("barbearia-do-ze.zubio.com.br/owner/login")
      expect(mail.html_part.decoded).to include("estudio-aurora.zubio.com.br/owner/login")
    end

    it "falls back to the host as the label for a tenant still without a name" do
      tenant = create(:tenant, :onboarding, subdomain: "abc123def456")
      create(:user, tenant: tenant, email: "ze@example.com", role: "owner")

      mail = described_class.login_links("ze@example.com")

      expect(mail.text_part.decoded).to include("abc123def456.zubio.com.br")
      expect(mail.text_part.decoded).not_to include("nil")
    end

    it "names only the queried address's establishments, never another owner's" do
      ze_tenant = create(:tenant, subdomain: "barbearia-do-ze", name: "Barbearia do Zé")
      ana_tenant = create(:tenant, subdomain: "estudio-aurora", name: "Estúdio Aurora")
      create(:user, tenant: ze_tenant, email: "ze@example.com", role: "owner")
      create(:user, tenant: ana_tenant, email: "ana@example.com", role: "owner")

      mail = described_class.login_links("ze@example.com")

      expect(mail.text_part.decoded).to include("Barbearia do Zé")
      expect(mail.text_part.decoded).not_to include("Estúdio Aurora")
      expect(mail.html_part.decoded).to include("Barbearia do Zé")
      expect(mail.html_part.decoded).not_to include("Estúdio Aurora")
    end

    it "delivers nothing when no owner matches the address" do
      expect(described_class.login_links("nobody@example.com").message.to).to be_nil
    end
  end
end
