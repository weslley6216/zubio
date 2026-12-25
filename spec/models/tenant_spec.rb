require "rails_helper"

RSpec.describe Tenant, type: :model do
  describe "subdomain" do
    it "is invalid without a subdomain" do
      tenant = build(:tenant, subdomain: nil)

      expect(tenant).not_to be_valid
    end

    it "is invalid with a reserved subdomain" do
      tenant = build(:tenant, subdomain: "admin")

      expect(tenant).not_to be_valid
    end

    it "is invalid with an uppercase subdomain" do
      tenant = build(:tenant, subdomain: "Barbershop")

      expect(tenant).not_to be_valid
    end

    it "is invalid with an underscore" do
      tenant = build(:tenant, subdomain: "joes_barbershop")

      expect(tenant).not_to be_valid
    end

    it "is invalid with a leading hyphen" do
      tenant = build(:tenant, subdomain: "-barbershop")

      expect(tenant).not_to be_valid
    end

    it "is invalid with fewer than 3 characters" do
      tenant = build(:tenant, subdomain: "ab")

      expect(tenant).not_to be_valid
    end

    it "is invalid with a duplicate subdomain" do
      create(:tenant, subdomain: "joes-barbershop")
      tenant = build(:tenant, subdomain: "joes-barbershop")

      expect(tenant).not_to be_valid
    end

    it "is valid with lowercase letters and a hyphen in the middle" do
      tenant = build(:tenant, subdomain: "joes-barbershop")

      expect(tenant).to be_valid
    end
  end

  describe "name" do
    it "does not require a name while the brand has not been named yet" do
      tenant = build(:tenant, :onboarding)

      expect(tenant).to be_valid
    end

    it "starts requiring a name once it is answered" do
      tenant = build(:tenant, :onboarding)
      tenant.name = ""

      tenant.valid?

      expect(tenant.errors[:name]).to be_present
    end

    it "uses the brand name message when the name is left blank" do
      tenant = build(:tenant, :onboarding)
      tenant.name = ""

      tenant.valid?

      expect(tenant.errors[:name]).to include(Tenant::NAME_REQUIRED_MESSAGE)
    end

    it "rejects a name longer than the maximum length" do
      tenant = build(:tenant, name: "a" * (Tenant::NAME_MAX_LENGTH + 1))

      expect(tenant).not_to be_valid
      expect(tenant.errors[:name]).to be_present
    end

    it "accepts a name at the maximum length" do
      tenant = build(:tenant, name: "a" * Tenant::NAME_MAX_LENGTH)

      expect(tenant).to be_valid
    end

    it "keeps an over-long name that predates the limit editable in every other field" do
      tenant = create(:tenant, name: "Studio")
      tenant.update_column(:name, "a" * (Tenant::NAME_MAX_LENGTH + 1))

      expect(tenant.update(status: "suspended")).to be(true)
    end
  end

  describe "status" do
    it "is active by default" do
      tenant = create(:tenant)

      expect(tenant).to be_active
    end
  end

  describe "associations" do
    it { is_expected.to have_one(:branding).dependent(:destroy) }
    it { is_expected.to have_many(:users).dependent(:restrict_with_error) }
    it { is_expected.to have_many(:professionals).dependent(:restrict_with_error) }
  end

  describe "#owner_icon_cache_key" do
    it "scopes the key to the tenant, the digest, the size and the purpose" do
      tenant = create(:tenant)
      branding = create(:branding, tenant: tenant)

      ActsAsTenant.with_tenant(tenant) do
        expect(tenant.owner_icon_cache_key(size: 192, purpose: "any")).to eq("t/#{tenant.id}/owner-icon/#{branding.owner_icon_digest}/192/any")
      end
    end

    it "differs between tenants for the same size and purpose" do
      tenant_a = create(:tenant)
      tenant_b = create(:tenant)

      key_a = ActsAsTenant.with_tenant(tenant_a) { tenant_a.owner_icon_cache_key(size: 192, purpose: "any") }
      key_b = ActsAsTenant.with_tenant(tenant_b) { tenant_b.owner_icon_cache_key(size: 192, purpose: "any") }

      expect(key_a).not_to eq(key_b)
    end
  end

  describe "#startup_image_cache_key" do
    let(:device) { { width: 390, height: 844, ratio: 3 } }

    it "scopes the client key to the tenant, the digest and the device" do
      tenant = create(:tenant)
      branding = create(:branding, tenant: tenant)

      ActsAsTenant.with_tenant(tenant) do
        expect(tenant.startup_image_cache_key(**device)).to eq("t/#{tenant.id}/startup/#{branding.startup_image_digest}/390x844@3")
      end
    end

    it "keeps the owner image under its own key" do
      tenant = create(:tenant)
      branding = create(:branding, tenant: tenant)

      ActsAsTenant.with_tenant(tenant) do
        expect(tenant.startup_image_cache_key(audience: :owner, **device)).to eq("t/#{tenant.id}/owner-startup/#{branding.startup_image_digest}/390x844@3")
      end
    end

    it "changes when the establishment is renamed, because the name is drawn on the image" do
      tenant = create(:tenant, name: "Old Name")
      create(:branding, tenant: tenant)
      key_before = ActsAsTenant.with_tenant(tenant) { tenant.startup_image_cache_key(**device) }

      tenant.update!(name: "New Name")

      expect(ActsAsTenant.with_tenant(tenant) { Tenant.find(tenant.id).startup_image_cache_key(**device) }).not_to eq(key_before)
    end

    it "differs between tenants for the same device" do
      tenant_a = create(:tenant)
      tenant_b = create(:tenant)

      key_a = ActsAsTenant.with_tenant(tenant_a) { tenant_a.startup_image_cache_key(**device) }
      key_b = ActsAsTenant.with_tenant(tenant_b) { tenant_b.startup_image_cache_key(**device) }

      expect(key_a).not_to eq(key_b)
    end
  end

  describe "#branding_or_default" do
    it "returns the tenant's branding when present" do
      tenant = create(:tenant)
      branding = create(:branding, tenant: tenant)

      expect(tenant.branding_or_default).to eq(branding)
    end

    it "falls back to the platform default when the tenant has no branding" do
      tenant = create(:tenant)

      ActsAsTenant.with_tenant(tenant) do
        expect(tenant.branding_or_default.accent_hex).to eq(Branding::DEFAULT_ACCENT)
      end
    end
  end

  describe "#initial" do
    it "is the first letter of the name in upper case" do
      tenant = build(:tenant, name: "estúdio aurora")

      expect(tenant.initial).to eq("E")
    end

    it "is nil when the establishment has no name yet" do
      tenant = build(:tenant, :onboarding)

      expect(tenant.initial).to be_nil
    end
  end

  describe "#branded?" do
    it "is true when the tenant's branding has a logo attached" do
      tenant = create(:tenant)
      create(:branding, :with_logo, tenant: tenant)

      ActsAsTenant.with_tenant(tenant) do
        expect(tenant.reload).to be_branded
      end
    end

    it "is false when the tenant's branding has no logo" do
      tenant = create(:tenant)
      create(:branding, tenant: tenant)

      ActsAsTenant.with_tenant(tenant) do
        expect(tenant.reload).not_to be_branded
      end
    end

    it "is false when the tenant has no branding at all" do
      tenant = create(:tenant)

      ActsAsTenant.with_tenant(tenant) do
        expect(tenant).not_to be_branded
      end
    end

    it "does not count another tenant's branded logo" do
      tenant = create(:tenant)
      other_tenant = create(:tenant)
      create(:branding, :with_logo, tenant: other_tenant)

      ActsAsTenant.with_tenant(tenant) do
        expect(tenant.reload).not_to be_branded
      end
    end
  end

  describe "#update_branding!" do
    it "updates the tenant name and the branding attributes atomically" do
      tenant = create(:tenant, name: "Old Name")
      create(:branding, tenant: tenant, accent_hex: "#4F46E5")

      ActsAsTenant.with_tenant(tenant) do
        tenant.update_branding!(tenant_attrs: { name: "New Name" }, branding_attrs: { accent_hex: "#2F6FED" }, remove_logo: false)

        expect(tenant.reload.name).to eq("New Name")
        expect(tenant.branding.reload.accent_hex).to eq("#2F6FED")
      end
    end

    it "rolls back the tenant name change when the branding attributes are invalid" do
      tenant = create(:tenant, name: "Old Name")
      create(:branding, tenant: tenant, accent_hex: "#4F46E5")

      expect {
        tenant.update_branding!(tenant_attrs: { name: "New Name" }, branding_attrs: { accent_hex: "not-a-hex" }, remove_logo: false)
      }.to raise_error(ActiveRecord::RecordInvalid)

      expect(tenant.reload.name).to eq("Old Name")
    end

    it "enqueues variant precomputation when a new logo is included" do
      tenant = create(:tenant)
      create(:branding, tenant: tenant)
      logo = fixture_file_upload("spec/fixtures/files/logo.png", "image/png")

      expect {
        tenant.update_branding!(tenant_attrs: { name: tenant.name }, branding_attrs: { accent_hex: "#4F46E5", logo: logo }, remove_logo: false)
      }.to have_enqueued_job(Branding::PrecomputeVariantsJob).with(tenant.id)
    end

    it "enqueues variant precomputation when only a color changes, because the startup image is painted with it" do
      tenant = create(:tenant)
      create(:branding, tenant: tenant, accent_hex: "#2F6FED")

      expect {
        tenant.update_branding!(tenant_attrs: { name: tenant.name }, branding_attrs: { accent_hex: "#4F46E5" }, remove_logo: false)
      }.to have_enqueued_job(Branding::PrecomputeVariantsJob).with(tenant.id)
    end

    it "enqueues variant precomputation when only the name changes, because the startup image shows it" do
      tenant = create(:tenant, name: "Old Name")
      create(:branding, tenant: tenant)

      expect {
        tenant.update_branding!(tenant_attrs: { name: "New Name" }, branding_attrs: {}, remove_logo: false)
      }.to have_enqueued_job(Branding::PrecomputeVariantsJob).with(tenant.id)
    end

    it "purges the current logo when remove_logo is true and no replacement is given" do
      tenant = create(:tenant)
      create(:branding, :with_logo, tenant: tenant)

      perform_enqueued_jobs do
        tenant.update_branding!(tenant_attrs: { name: tenant.name }, branding_attrs: { accent_hex: "#4F46E5" }, remove_logo: true)
      end

      expect(tenant.branding.reload.logo).not_to be_attached
    end

    it "does not purge the logo when a replacement is uploaded even if remove_logo is true" do
      tenant = create(:tenant)
      create(:branding, :with_logo, tenant: tenant)
      logo = fixture_file_upload("spec/fixtures/files/logo.png", "image/png")

      ActsAsTenant.with_tenant(tenant) do
        perform_enqueued_jobs do
          tenant.update_branding!(tenant_attrs: { name: tenant.name }, branding_attrs: { accent_hex: "#4F46E5", logo: logo }, remove_logo: true)
        end

        expect(tenant.branding.reload.logo).to be_attached
      end
    end

    it "renames a tenant that has no branding yet without creating one" do
      tenant = create(:tenant, name: "Old Name")

      ActsAsTenant.with_tenant(tenant) do
        tenant.update_branding!(tenant_attrs: { name: "New Name" }, branding_attrs: {}, remove_logo: false)

        expect(tenant.reload.name).to eq("New Name")
        expect(tenant.branding).to be_nil
      end
    end

    it "creates the missing branding with the default color when a color is saved for a tenant that had none" do
      tenant = create(:tenant)

      ActsAsTenant.with_tenant(tenant) do
        tenant.update_branding!(tenant_attrs: { name: tenant.name }, branding_attrs: { accent_hex: "#2F6FED" }, remove_logo: false)

        expect(tenant.reload.branding.accent_hex).to eq("#2F6FED")
      end
    end
  end

  describe ".provision_owner!" do
    it "returns the owner it created for the new tenant" do
      owner = described_class.provision_owner!(owner_attributes: { name: "Ana Lima", email: "ana@example.com", password: "s3cr3t123" })

      expect(owner).to be_owner
    end

    it "gives the tenant no name yet" do
      owner = described_class.provision_owner!(owner_attributes: { name: "Ana Lima", email: "ana@example.com", password: "s3cr3t123" })

      expect(owner.tenant.name).to be_nil
    end

    it "gives the tenant a provisional address that leaks neither the owner's name nor their email" do
      owner = described_class.provision_owner!(owner_attributes: { name: "Ana Lima", email: "ana@example.com", password: "s3cr3t123" })

      expect(owner.tenant.subdomain).not_to include("ana")
    end

    it "leaves the tenant's onboarding unfinished" do
      owner = described_class.provision_owner!(owner_attributes: { name: "Ana Lima", email: "ana@example.com", password: "s3cr3t123" })

      expect(owner.tenant.onboarding_completed?).to be(false)
    end

    it "rolls back the tenant when the owner attributes are invalid" do
      ActsAsTenant.without_tenant do
        expect { described_class.provision_owner!(owner_attributes: { name: "Ana Lima", email: "ana@example.com", password: "" }) }
          .to raise_error(ActiveRecord::RecordInvalid)
          .and change(Tenant, :count).by(0)
          .and change(User, :count).by(0)
          .and change(Professional, :count).by(0)
      end
    end

    it "creates a professional for the new tenant's owner" do
      owner = described_class.provision_owner!(owner_attributes: { name: "Ana Lima", email: "ana@example.com", password: "s3cr3t123" })

      professionals = ActsAsTenant.with_tenant(owner.tenant) { Professional.all }

      expect(professionals.count).to eq(1)
    end

    it "names the owner's professional after them and links it to their login" do
      owner = described_class.provision_owner!(owner_attributes: { name: "Ana Lima", email: "ana@example.com", password: "s3cr3t123" })

      professional = ActsAsTenant.with_tenant(owner.tenant) { Professional.sole }

      expect(professional).to have_attributes(display_name: "Ana Lima", user_id: owner.id)
    end

    it "creates the owner's professional active" do
      owner = described_class.provision_owner!(owner_attributes: { name: "Ana Lima", email: "ana@example.com", password: "s3cr3t123" })

      professional = ActsAsTenant.with_tenant(owner.tenant) { Professional.sole }

      expect(professional).to be_active
    end

    it "keeps each establishment's professional inside its own tenant" do
      aurora = described_class.provision_owner!(owner_attributes: { name: "Ana Lima", email: "ana@example.com", password: "s3cr3t123" }).tenant
      described_class.provision_owner!(owner_attributes: { name: "José Silva", email: "ze@example.com", password: "s3cr3t123" })

      professionals = ActsAsTenant.with_tenant(aurora) { Professional.all }

      expect(professionals.map(&:display_name)).to eq([ "Ana Lima" ])
    end
  end

  describe ".derive_subdomain" do
    it "slugifies the brand name" do
      subdomain = Tenant.derive_subdomain("Barbearia do Zé")

      expect(subdomain).to eq("barbearia-do-ze")
    end

    it "normalizes accents and spaces" do
      subdomain = Tenant.derive_subdomain("Estúdio   Aurora")

      expect(subdomain).to eq("estudio-aurora")
    end

    it "disambiguates with a numeric suffix when the base is already taken" do
      create(:tenant, subdomain: "barbearia-do-ze")

      subdomain = Tenant.derive_subdomain("Barbearia do Zé")

      expect(subdomain).to eq("barbearia-do-ze-2")
    end

    it "does not hand out a reserved subdomain" do
      subdomain = Tenant.derive_subdomain("Admin")

      expect(subdomain).to eq("admin-2")
    end
  end

  describe "#onboarding_completed?" do
    it "is false for a tenant still in onboarding" do
      tenant = build(:tenant, :onboarding)

      expect(tenant.onboarding_completed?).to be(false)
    end

    it "is true once the completion timestamp is set" do
      tenant = build(:tenant, onboarding_completed_at: Time.current)

      expect(tenant.onboarding_completed?).to be(true)
    end
  end

  describe "#complete_onboarding!" do
    let(:answers) do
      {
        name: "Barbearia do Zé",
        branding_attrs: { accent_hex: "#2F6FED" },
        services_attrs: [ { name: "Corte", duration_minutes: 45, price: "90,00" } ],
        schedule: { weekdays: [ 2, 3 ], opens_at: "09:00", closes_at: "18:00", break_starts_at: nil, break_ends_at: nil }
      }
    end

    it "writes brand, name, derived address, services and schedule in one shot" do
      tenant = create(:tenant, :onboarding, subdomain: "abc123def456")
      owner = create(:user, tenant: tenant, name: "Ana Lima", email: "ana@example.com")
      professional = create(:professional, tenant: tenant, user: owner)

      ActsAsTenant.with_tenant(tenant) do
        tenant.complete_onboarding!(professional: professional, **answers)

        expect(tenant.reload).to have_attributes(name: "Barbearia do Zé", subdomain: "barbearia-do-ze")
        expect(tenant.branding.accent_hex).to eq("#2F6FED")
        expect(Service.pluck(:name)).to eq([ "Corte" ])
        expect(professional.working_hours.count).to eq(2)
        expect(tenant.onboarding_completed?).to be(true)
      end
    end

    it "enqueues the app artwork for its own tenant, so it is ready before the owner installs the app" do
      tenant = create(:tenant, :onboarding, subdomain: "abc123def456")
      owner = create(:user, tenant: tenant, name: "Ana Lima", email: "ana@example.com")
      professional = create(:professional, tenant: tenant, user: owner)

      ActsAsTenant.with_tenant(tenant) do
        expect { tenant.complete_onboarding!(professional: professional, **answers) }
          .to have_enqueued_job(Branding::PrecomputeVariantsJob).with(tenant.id)
      end
    end

    it "rolls the whole thing back when one answer is invalid, leaving nothing written" do
      tenant = create(:tenant, :onboarding, subdomain: "abc123def456")
      owner = create(:user, tenant: tenant, name: "Ana Lima", email: "ana@example.com")
      professional = create(:professional, tenant: tenant, user: owner)

      ActsAsTenant.with_tenant(tenant) do
        expect { tenant.complete_onboarding!(professional: professional, **answers.merge(services_attrs: [ { name: "Corte", duration_minutes: 45, price: "abc" } ])) }
          .to raise_error(Tenant::OnboardingRejected)

        expect(tenant.reload).to have_attributes(name: nil)
        expect(tenant.onboarding_completed?).to be(false)
        expect(Service.count).to eq(0)
        expect(professional.working_hours.count).to eq(0)
      end
    end

    it "exposes every invalid record at once and writes nothing" do
      tenant = create(:tenant, :onboarding, subdomain: "abc123def456")
      owner = create(:user, tenant: tenant, name: "Ana Lima", email: "ana@example.com")
      professional = create(:professional, tenant: tenant, user: owner)

      ActsAsTenant.with_tenant(tenant) do
        expect { tenant.complete_onboarding!(professional: professional, **answers.merge(services_attrs: [ { name: "Corte", duration_minutes: 45, price: "abc" } ], branding_attrs: { accent_hex: "not-a-hex" })) }
          .to raise_error(Tenant::OnboardingRejected) do |rejection|
            expect(rejection.branding.errors[:accent_hex]).to be_present
            expect(rejection.services.first.errors[:price_cents]).to be_present
          end

        expect(Service.count).to eq(0)
        expect(tenant.reload.onboarding_completed?).to be(false)
      end
    end

    it "flags a repeated service name even when another answer is also refused" do
      tenant = create(:tenant, :onboarding, subdomain: "abc123def456")
      owner = create(:user, tenant: tenant, name: "Ana Lima", email: "ana@example.com")
      professional = create(:professional, tenant: tenant, user: owner)
      repeated = [ { name: "Corte", duration_minutes: 45, price: "90,00" }, { name: "Corte", duration_minutes: 30, price: "50,00" } ]

      ActsAsTenant.with_tenant(tenant) do
        expect { tenant.complete_onboarding!(professional: professional, **answers.merge(name: "", services_attrs: repeated)) }
          .to raise_error(Tenant::OnboardingRejected) do |rejection|
            expect(rejection.tenant.errors[:name]).to be_present
            expect(rejection.services.last.errors[:name]).to include(Service::NAME_TAKEN_MESSAGE)
            expect(rejection.services.first.errors[:name]).to be_empty
          end
      end
    end

    it "reports only the missing name, not a repetition, for two services left without a name" do
      tenant = create(:tenant, :onboarding, subdomain: "abc123def456")
      owner = create(:user, tenant: tenant, name: "Ana Lima", email: "ana@example.com")
      professional = create(:professional, tenant: tenant, user: owner)
      nameless = [ { name: "", duration_minutes: 45, price: "90,00" }, { name: "", duration_minutes: 30, price: "50,00" } ]

      ActsAsTenant.with_tenant(tenant) do
        expect { tenant.complete_onboarding!(professional: professional, **answers.merge(services_attrs: nameless)) }
          .to raise_error(Tenant::OnboardingRejected) do |rejection|
            expect(rejection.services.last.errors[:name]).to eq([ Service::NAME_REQUIRED_MESSAGE ])
          end
      end
    end

    it "refuses an inverted lunch break before writing any hour" do
      tenant = create(:tenant, :onboarding, subdomain: "abc123def456")
      owner = create(:user, tenant: tenant, name: "Ana Lima", email: "ana@example.com")
      professional = create(:professional, tenant: tenant, user: owner)
      inverted = { weekdays: [ 2 ], opens_at: "09:00", closes_at: "18:00", break_starts_at: "14:00", break_ends_at: "12:00" }

      ActsAsTenant.with_tenant(tenant) do
        expect { tenant.complete_onboarding!(professional: professional, **answers.merge(schedule: inverted)) }
          .to raise_error(Tenant::OnboardingRejected) { |rejection| expect(rejection.schedule.errors[:break_ends_at]).to be_present }

        expect(professional.working_hours.count).to eq(0)
      end
    end

    it "refuses to finish when no weekday was marked" do
      tenant = create(:tenant, :onboarding, subdomain: "abc123def456")
      owner = create(:user, tenant: tenant, name: "Ana Lima", email: "ana@example.com")
      professional = create(:professional, tenant: tenant, user: owner)

      ActsAsTenant.with_tenant(tenant) do
        expect { tenant.complete_onboarding!(professional: professional, **answers.merge(schedule: { weekdays: [], opens_at: "09:00", closes_at: "18:00", break_starts_at: nil, break_ends_at: nil })) }
          .to raise_error(Tenant::OnboardingRejected) { |rejection| expect(rejection.schedule.errors[:weekdays]).to be_present }

        expect(tenant.reload.onboarding_completed?).to be(false)
        expect(professional.working_hours.count).to eq(0)
      end
    end

    it "disambiguates the address with a suffix when the brand name collides" do
      create(:tenant, subdomain: "barbearia-do-ze")
      tenant = create(:tenant, :onboarding, subdomain: "abc123def456")
      owner = create(:user, tenant: tenant, name: "Ana Lima", email: "ana@example.com")
      professional = create(:professional, tenant: tenant, user: owner)

      ActsAsTenant.with_tenant(tenant) { tenant.complete_onboarding!(professional: professional, **answers) }

      expect(tenant.reload.subdomain).to eq("barbearia-do-ze-2")
    end

    it "writes only to the target tenant" do
      tenant = create(:tenant, :onboarding, subdomain: "abc123def456")
      owner = create(:user, tenant: tenant, name: "Ana Lima", email: "ana@example.com")
      professional = create(:professional, tenant: tenant, user: owner)
      other_tenant = create(:tenant, :onboarding, subdomain: "other123abc456")

      ActsAsTenant.with_tenant(tenant) { tenant.complete_onboarding!(professional: professional, **answers) }

      expect(other_tenant.reload).to have_attributes(name: nil)
      ActsAsTenant.with_tenant(other_tenant) { expect(Service.count).to eq(0) }
    end
  end

  describe "#destroy" do
    it "refuses to destroy a tenant that still has users" do
      tenant = create(:tenant)
      create(:user, tenant: tenant)

      ActsAsTenant.with_tenant(tenant) do
        expect { tenant.destroy }.to change(Tenant, :count).by(0)
      end
    end

    it "refuses to destroy a tenant that still has professionals" do
      tenant = create(:tenant)
      create(:professional, :without_user, tenant: tenant)

      ActsAsTenant.with_tenant(tenant) do
        expect { tenant.destroy }.to change(Tenant, :count).by(0)
      end
    end

    it "refuses to destroy a tenant that still has services" do
      tenant = create(:tenant)
      create(:service, tenant: tenant)

      ActsAsTenant.with_tenant(tenant) do
        expect { tenant.destroy }.to change(Tenant, :count).by(0)
      end
    end

    it "refuses to destroy a tenant that still has clients" do
      tenant = create(:tenant)
      create(:client, tenant: tenant)

      ActsAsTenant.with_tenant(tenant) do
        expect { tenant.destroy }.to change(Tenant, :count).by(0)
      end
    end

    it "destroys a tenant with nothing left attached to it" do
      tenant = create(:tenant)

      ActsAsTenant.with_tenant(tenant) do
        expect { tenant.destroy }.to change(Tenant, :count).by(-1)
      end
    end
  end

  describe ".subdomain_status" do
    it "is available for a well-formed subdomain nobody holds" do
      expect(Tenant.subdomain_status("estudio-aurora")).to eq(:available)
    end

    it "is taken once an establishment holds it" do
      create(:tenant, subdomain: "estudio-aurora")

      expect(Tenant.subdomain_status("estudio-aurora")).to eq(:taken)
    end

    it "is excluded for a subdomain the platform reserves" do
      expect(Tenant.subdomain_status("admin")).to eq(:exclusion)
    end

    it "is invalid for characters the format does not allow" do
      expect(Tenant.subdomain_status("estudio aurora")).to eq(:invalid)
    end

    it "is too short below the minimum length" do
      expect(Tenant.subdomain_status("ab")).to eq(:too_short)
    end

    it "is too long above the maximum length" do
      expect(Tenant.subdomain_status("a" * 64)).to eq(:too_long)
    end

    it "is blank for an empty subdomain" do
      expect(Tenant.subdomain_status("")).to eq(:blank)
    end
  end

  describe "#canonical_host" do
    it "is the subdomain under the platform host" do
      tenant = build(:tenant, subdomain: "estudio-aurora")

      expect(tenant.canonical_host).to eq("estudio-aurora.zubio.com.br")
    end

    it "is the custom domain once it is verified" do
      tenant = build(:tenant, :with_verified_custom_domain, subdomain: "estudio-aurora")

      expect(tenant.canonical_host).to eq("barbeariadoze.com.br")
    end

    it "stays on the subdomain while the custom domain is unverified" do
      tenant = build(:tenant, :with_pending_custom_domain, subdomain: "estudio-aurora")

      expect(tenant.canonical_host).to eq("estudio-aurora.zubio.com.br")
    end
  end

  describe "custom_domain" do
    it "is valid with a well-formed custom domain" do
      tenant = build(:tenant, custom_domain: "barbeariadoze.com.br")

      expect(tenant).to be_valid
    end

    it "is invalid with a malformed custom domain" do
      tenant = build(:tenant, custom_domain: "not a domain")

      expect(tenant).not_to be_valid
    end

    it "is invalid with a custom domain already used by another tenant" do
      create(:tenant, custom_domain: "barbeariadoze.com.br")
      tenant = build(:tenant, custom_domain: "barbeariadoze.com.br")

      expect(tenant).not_to be_valid
    end

    it "is invalid when the custom domain is a subdomain of the platform host" do
      tenant = build(:tenant, custom_domain: "sub.#{Tenant::PLATFORM_HOST}")

      expect(tenant).not_to be_valid
    end

    it "is invalid when the custom domain is a subdomain of the platform host in a different case" do
      tenant = build(:tenant, custom_domain: "SUB.#{Tenant::PLATFORM_HOST.upcase}")

      expect(tenant).not_to be_valid
    end
  end

  describe "#manifest_identity" do
    it "derives the id from the subdomain" do
      tenant = create(:tenant, subdomain: "joes-barbershop")

      expect(tenant.manifest_identity[:id]).to eq("/?tenant=joes-barbershop")
    end

    it "uses the tenant name" do
      tenant = create(:tenant, name: "Barbearia do Zé")

      expect(tenant.manifest_identity[:name]).to eq("Barbearia do Zé")
    end

    it "falls back to Zubio for name and short_name while the establishment has none" do
      tenant = create(:tenant, :onboarding)

      expect(tenant.manifest_identity[:name]).to eq("Zubio")
      expect(tenant.manifest_identity[:short_name]).to eq("Zubio")
    end

    it "truncates the short_name to 12 characters without an ellipsis" do
      tenant = create(:tenant, name: "Barbearia do Zé Cortes")

      expect(tenant.manifest_identity[:short_name]).to eq("Barbearia do")
    end

    it "sets standalone display and portrait orientation for installability" do
      tenant = create(:tenant)

      expect(tenant.manifest_identity[:display]).to eq("standalone")
      expect(tenant.manifest_identity[:orientation]).to eq("portrait")
    end

    it "differs between tenants" do
      tenant_a = create(:tenant, subdomain: "salon-a")
      tenant_b = create(:tenant, subdomain: "salon-b")

      expect(tenant_a.manifest_identity[:id]).not_to eq(tenant_b.manifest_identity[:id])
    end

    context "owner audience" do
      it "serves the owner app on the panel with its own scope" do
        tenant = create(:tenant)

        identity = tenant.manifest_identity(audience: :owner)

        expect(identity[:start_url]).to eq("/owner/panel")
        expect(identity[:scope]).to eq("/owner")
      end

      it "names the owner app Agenda with the establishment after it" do
        tenant = create(:tenant, name: "Barbearia do Zé")

        identity = tenant.manifest_identity(audience: :owner)

        expect(identity[:name]).to eq("Agenda · Barbearia do Zé")
        expect(identity[:short_name]).to eq("Agenda")
      end

      it "gives the owner app an id distinct from the client app, so both coexist" do
        tenant = create(:tenant, subdomain: "joes-barbershop")

        owner_id = tenant.manifest_identity(audience: :owner)[:id]

        expect(owner_id).to eq("/owner?tenant=joes-barbershop")
        expect(owner_id).not_to eq(tenant.manifest_identity[:id])
      end

      it "keeps the client identity unchanged when no audience is given" do
        tenant = create(:tenant, subdomain: "joes-barbershop")

        identity = tenant.manifest_identity

        expect(identity[:id]).to eq("/?tenant=joes-barbershop")
        expect(identity[:start_url]).to eq("/")
        expect(identity[:scope]).to eq("/")
      end

      it "isolates the owner identity between tenants" do
        tenant_b = create(:tenant, subdomain: "salon-b", name: "Salão B")
        tenant_a = create(:tenant, subdomain: "salon-a", name: "Salão A")

        identity_a = tenant_a.manifest_identity(audience: :owner)
        identity_b = tenant_b.manifest_identity(audience: :owner)

        expect(identity_a[:id]).not_to eq(identity_b[:id])
        expect(identity_a[:name]).not_to eq(identity_b[:name])
      end
    end
  end

  describe ".platform_host?" do
    it "recognizes the platform apex and its subdomains" do
      expect(Tenant.platform_host?("zubio.com.br")).to be(true)
      expect(Tenant.platform_host?("estudio-aurora.zubio.com.br")).to be(true)
      expect(Tenant.platform_host?("www.zubio.com.br")).to be(true)
    end

    it "does not mistake a lookalike or custom domain for a platform host" do
      expect(Tenant.platform_host?("barbeariadoze.com.br")).to be(false)
      expect(Tenant.platform_host?("evilzubio.com.br")).to be(false)
    end
  end
end
