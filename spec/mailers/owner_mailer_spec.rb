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
      create(:branding, tenant: other_tenant, brand_600: "#8E4B6B")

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
      mail = described_class.password_reset(tenant.id, owner.id, "reset-token")

      expect(mail.to).to eq([ "ana@example.com" ])
    end

    it "names the password reset in the subject" do
      mail = described_class.password_reset(tenant.id, owner.id, "reset-token")

      expect(mail.subject).to eq("Recuperação de senha no Zubio")
    end

    it "comes from Zubio, never the tenant" do
      mail = described_class.password_reset(tenant.id, owner.id, "reset-token")

      expect(mail[:from].display_names).to eq([ "Zubio" ])
      expect(mail.from).to eq([ "no-reply@zubio.com.br" ])
    end

    it "is delivered as HTML with a plain-text alternative" do
      mail = described_class.password_reset(tenant.id, owner.id, "reset-token")

      expect(mail.mime_type).to eq("multipart/alternative")
      expect(mail.parts.map(&:mime_type)).to eq([ "text/plain", "text/html" ])
    end

    it "carries the reset link on the establishment's host, in both parts" do
      mail = described_class.password_reset(tenant.id, owner.id, "reset-token")

      expect(mail.text_part.decoded).to include("barbearia-do-ze.zubio.com.br/owner/password_reset/edit?token=reset-token")
      expect(mail.html_part.decoded).to include("barbearia-do-ze.zubio.com.br/owner/password_reset/edit?token=reset-token")
    end

    it "warns that only the latest link works, in the plain-text part" do
      mail = described_class.password_reset(tenant.id, owner.id, "reset-token")

      expect(mail.text_part.decoded).to include("só o link mais recente funciona")
    end

    it "greets the owner by name in the plain-text part" do
      mail = described_class.password_reset(tenant.id, owner.id, "reset-token")

      expect(mail.text_part.decoded).to include("Ana Lima")
    end

    it "refuses to render an owner who belongs to another tenant" do
      other_owner = create(:user, tenant: create(:tenant, subdomain: "salon-b"), role: "owner")

      expect { described_class.password_reset(tenant.id, other_owner.id, "reset-token").message }
        .to raise_error(ActiveRecord::RecordNotFound)
    end
  end

  describe "#new_appointment" do
    let(:tenant) { create(:tenant, subdomain: "estudio-aurora", name: "Estúdio Aurora") }
    let(:owner) { create(:user, tenant: tenant, name: "Ana Lima", email: "ana@example.com", role: "owner") }
    let(:appointment) do
      professional = create(:professional, tenant: tenant)
      service = create(:service, tenant: tenant, name: "Design de sobrancelhas")
      client = create(:client, tenant: tenant, name: "Ana Paula Ribeiro", phone: "11988771234")
      create(:appointment, tenant: tenant, professional: professional, service: service, client: client,
        starts_at: Time.zone.local(2026, 11, 10, 9, 0))
    end

    it "is addressed to the establishment's owner" do
      owner

      mail = described_class.new_appointment(tenant.id, appointment.id)

      expect(mail.to).to eq([ "ana@example.com" ])
    end

    it "names the client and her phone number" do
      owner

      mail = described_class.new_appointment(tenant.id, appointment.id)

      expect(mail.body.to_s).to include("Ana Paula Ribeiro")
      expect(mail.body.to_s).to include("11988771234")
    end

    it "carries the day and time of the appointment" do
      owner

      mail = described_class.new_appointment(tenant.id, appointment.id)

      expect(mail.body.to_s).to include("10/11/2026")
      expect(mail.body.to_s).to include("09:00")
    end

    it "names the booked service" do
      owner

      mail = described_class.new_appointment(tenant.id, appointment.id)

      expect(mail.body.to_s).to include("Design de sobrancelhas")
    end

    it "greets the owner by name" do
      owner

      mail = described_class.new_appointment(tenant.id, appointment.id)

      expect(mail.body.to_s).to include("Ana Lima")
    end

    it "does not name the client in the subject" do
      owner

      mail = described_class.new_appointment(tenant.id, appointment.id)

      expect(mail.subject).to eq("Novo agendamento")
    end

    it "is delivered as plain text" do
      owner

      mail = described_class.new_appointment(tenant.id, appointment.id)

      expect(mail.mime_type).to eq("text/plain")
    end

    it "points to the owner agenda on the establishment's host" do
      owner

      mail = described_class.new_appointment(tenant.id, appointment.id)

      expect(mail.body.to_s).to include("estudio-aurora.zubio.com.br/owner/appointments")
    end

    it "addresses only the appointment tenant's owner, never another tenant's" do
      ze = create(:tenant, subdomain: "barbearia-do-ze", name: "Barbearia do Zé")
      create(:user, tenant: ze, email: "ze@example.com", role: "owner")
      owner

      mail = described_class.new_appointment(tenant.id, appointment.id)

      expect(mail.to).to eq([ "ana@example.com" ])
    end

    it "cannot be built from an appointment id outside the given tenant" do
      owner
      ze = create(:tenant, subdomain: "barbearia-do-ze", name: "Barbearia do Zé")
      ze_appointment = create(:appointment, tenant: ze)

      expect { described_class.new_appointment(tenant.id, ze_appointment.id).message }
        .to raise_error(ActiveRecord::RecordNotFound)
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

    it "carries the tenant login link with the email already in the prefill parameter, in both parts" do
      tenant = create(:tenant, subdomain: "barbearia-do-ze", name: "Barbearia do Zé")
      create(:user, tenant: tenant, email: "ze@example.com", role: "owner")

      mail = described_class.login_links("ze@example.com")

      expect(mail.text_part.decoded).to include("barbearia-do-ze.zubio.com.br/owner/session/new?email=ze%40example.com")
      expect(mail.html_part.decoded).to include("barbearia-do-ze.zubio.com.br/owner/session/new?email=ze%40example.com")
    end

    it "lists one link per establishment the address owns, in both parts" do
      first_tenant = create(:tenant, subdomain: "barbearia-do-ze", name: "Barbearia do Zé")
      second_tenant = create(:tenant, subdomain: "estudio-aurora", name: "Estúdio Aurora")
      create(:user, tenant: first_tenant, email: "ze@example.com", role: "owner")
      create(:user, tenant: second_tenant, email: "ze@example.com", role: "owner")

      mail = described_class.login_links("ze@example.com")

      expect(mail.text_part.decoded).to include("barbearia-do-ze.zubio.com.br/owner/session/new")
      expect(mail.text_part.decoded).to include("estudio-aurora.zubio.com.br/owner/session/new")
      expect(mail.html_part.decoded).to include("barbearia-do-ze.zubio.com.br/owner/session/new")
      expect(mail.html_part.decoded).to include("estudio-aurora.zubio.com.br/owner/session/new")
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
