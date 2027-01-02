require "rails_helper"

RSpec.describe "Owner brand logo", type: :request do
  let(:tenant) { create(:tenant, subdomain: "barbearia-do-ze", name: "Barbearia do Zé") }
  let(:owner) { create(:user, tenant: tenant, email: "ze@example.com", password: "s3cr3t123") }

  describe "GET /owner/brand_logo/edit" do
    it "shows the initial and both the gallery and the camera action when there is no logo" do
      create(:branding, tenant: tenant, accent_hex: "#4F46E5")
      sign_in_owner(owner)

      get edit_owner_brand_logo_path

      expect(response).to have_http_status(:ok)
      expect(response.body).to include(Components::Owner::BrandQuestion::Logo::GALLERY_LABEL)
      expect(response.body).to include(Components::Owner::BrandQuestion::Logo::CAMERA_LABEL)
      expect(response.body).to include(">B</span>")
      expect(response.body).not_to include("/rails/active_storage/representations/proxy/")
    end

    it "offers Ajustar when a logo is present" do
      create(:branding, :with_logo, tenant: tenant, accent_hex: "#4F46E5")
      sign_in_owner(owner)

      get edit_owner_brand_logo_path

      expect(response.body).to include("Ajustar")
      expect(response.body).to include(%(data-controller="logo-crop"))
    end

    it "offers to go back to the initial when there is a logo" do
      create(:branding, :with_logo, tenant: tenant)
      sign_in_owner(owner)

      get edit_owner_brand_logo_path

      button = Nokogiri::HTML5(response.body).at_css("button[name='branding[remove_logo]']")
      expect(button.text).to eq("Remover e voltar para a inicial")
    end

    it "offers no removal without a logo" do
      create(:branding, tenant: tenant)
      sign_in_owner(owner)

      get edit_owner_brand_logo_path

      expect(response.body).to include("Salvar logo")
      expect(response.body).not_to include("branding[remove_logo]")
    end

    it "sends an anonymous visitor to the login" do
      host! "#{tenant.subdomain}.zubio.com.br"

      get edit_owner_brand_logo_path

      expect(response).to redirect_to(new_owner_session_path)
    end
  end

  describe "PATCH /owner/brand_logo" do
    it "saves a valid logo and enqueues variant precomputation, leaving the name untouched" do
      create(:branding, tenant: tenant, accent_hex: "#4F46E5")
      sign_in_owner(owner)
      logo = Rack::Test::UploadedFile.new(Rails.root.join("spec/fixtures/files/logo.png"), "image/png")

      expect {
        patch owner_brand_logo_path, params: { branding: { logo: logo } }
      }.to have_enqueued_job(Branding::PrecomputeVariantsJob).with(tenant.id)

      expect(response).to redirect_to(edit_owner_brand_logo_path)
      ActsAsTenant.with_tenant(tenant) do
        expect(tenant.reload.branding.logo).to be_attached
        expect(tenant.name).to eq("Barbearia do Zé")
      end
    end

    it "removes the logo and shows the initial again" do
      create(:branding, :with_logo, tenant: tenant, accent_hex: "#4F46E5")
      sign_in_owner(owner)

      perform_enqueued_jobs do
        patch owner_brand_logo_path, params: { branding: { remove_logo: "1" } }
      end
      follow_redirect!

      ActsAsTenant.with_tenant(tenant) { expect(tenant.reload.branding.logo).not_to be_attached }
      expect(response.body).to include(">B</span>")
    end

    it "saves logo, logo_source and the crop frame together" do
      create(:branding, tenant: tenant, accent_hex: "#4F46E5")
      sign_in_owner(owner)
      logo = Rack::Test::UploadedFile.new(Rails.root.join("spec/fixtures/files/logo.png"), "image/png")
      logo_source = Rack::Test::UploadedFile.new(Rails.root.join("spec/fixtures/files/logo-wide.png"), "image/png")

      expect {
        patch owner_brand_logo_path, params: { branding: { logo: logo, logo_source: logo_source, logo_frame: '{"scale":1.5,"x":0.1,"y":-0.1}' } }
      }.to have_enqueued_job(Branding::PrecomputeVariantsJob).with(tenant.id)

      ActsAsTenant.with_tenant(tenant) do
        branding = tenant.reload.branding
        expect(branding.logo).to be_attached
        expect(branding.logo_source).to be_attached
        expect(branding.logo_frame).to eq({ "scale" => 1.5, "x" => 0.1, "y" => -0.1 })
      end
    end

    it "removes the logo even when a new image was chosen before tapping remove" do
      create(:branding, :with_logo, tenant: tenant)
      sign_in_owner(owner)
      logo = Rack::Test::UploadedFile.new(Rails.root.join("spec/fixtures/files/logo-blue.png"), "image/png")

      perform_enqueued_jobs do
        patch owner_brand_logo_path, params: { branding: { remove_logo: "1", logo: logo } }
      end

      ActsAsTenant.with_tenant(tenant) { expect(tenant.reload.branding.logo).not_to be_attached }
    end

    it "drops the previous original and its frame when the new logo comes without them" do
      create(:branding, :with_logo, :with_logo_source, :with_logo_frame, tenant: tenant)
      sign_in_owner(owner)
      logo = Rack::Test::UploadedFile.new(Rails.root.join("spec/fixtures/files/logo-blue.png"), "image/png")

      perform_enqueued_jobs { patch owner_brand_logo_path, params: { branding: { logo: logo } } }

      ActsAsTenant.with_tenant(tenant) do
        branding = tenant.reload.branding
        expect(branding.logo.filename.to_s).to eq("logo-blue.png")
        expect(branding.logo_source).not_to be_attached
        expect(branding.logo_frame).to eq({})
      end
    end

    it "ignores a frame that is not an object" do
      create(:branding, :with_logo, tenant: tenant)
      sign_in_owner(owner)

      patch owner_brand_logo_path, params: { branding: { logo_frame: "5" } }

      expect(response).to redirect_to(edit_owner_brand_logo_path)
      ActsAsTenant.with_tenant(tenant) { expect(tenant.reload.branding.logo_frame).to eq({}) }
    end

    it "purges logo_source and clears the frame when the logo is removed" do
      create(:branding, :with_logo, :with_logo_source, :with_logo_frame, tenant: tenant, accent_hex: "#4F46E5")
      sign_in_owner(owner)

      perform_enqueued_jobs do
        patch owner_brand_logo_path, params: { branding: { remove_logo: "1" } }
      end

      ActsAsTenant.with_tenant(tenant) do
        branding = tenant.reload.branding
        expect(branding.logo).not_to be_attached
        expect(branding.logo_source).not_to be_attached
        expect(branding.logo_frame).to eq({})
      end
    end

    it "does not touch another establishment's logo_source on removal" do
      other_tenant = create(:tenant, subdomain: "estudio-aurora", name: "Estúdio Aurora")
      create(:branding, :with_logo, :with_logo_source, :with_logo_frame, tenant: other_tenant)
      create(:branding, :with_logo, :with_logo_source, :with_logo_frame, tenant: tenant, accent_hex: "#4F46E5")
      sign_in_owner(owner)

      perform_enqueued_jobs do
        patch owner_brand_logo_path, params: { branding: { remove_logo: "1" } }
      end

      ActsAsTenant.with_tenant(other_tenant) do
        branding = other_tenant.branding.reload
        expect(branding.logo_source).to be_attached
        expect(branding.logo_frame).not_to eq({})
      end
    end

    it "rejects an unsupported file type without attaching it" do
      create(:branding, tenant: tenant, accent_hex: "#4F46E5")
      sign_in_owner(owner)
      pdf = Rack::Test::UploadedFile.new(StringIO.new("%PDF-1.4 fake pdf content"), "application/pdf", original_filename: "logo.pdf")

      patch owner_brand_logo_path, params: { branding: { logo: pdf } }

      expect(response).to have_http_status(:unprocessable_content)
      ActsAsTenant.with_tenant(tenant) { expect(tenant.reload.branding.logo).not_to be_attached }
    end

    it "does not touch another establishment's logo" do
      other_tenant = create(:tenant, subdomain: "estudio-aurora", name: "Estúdio Aurora")
      create(:branding, :with_logo, tenant: other_tenant)
      create(:branding, :with_logo, tenant: tenant, accent_hex: "#4F46E5")
      sign_in_owner(owner)

      perform_enqueued_jobs do
        patch owner_brand_logo_path, params: { branding: { remove_logo: "1" } }
      end

      ActsAsTenant.with_tenant(tenant) { expect(tenant.branding.reload.logo).not_to be_attached }
      ActsAsTenant.with_tenant(other_tenant) { expect(other_tenant.branding.reload.logo).to be_attached }
    end

    it "rejects a file whose bytes are not an image, keeping the previous logo" do
      branding = create(:branding, :with_logo, tenant: tenant, accent_hex: "#4F46E5")
      original_blob_id = ActsAsTenant.with_tenant(tenant) { branding.logo.blob.id }
      sign_in_owner(owner)
      fake_png = Rack::Test::UploadedFile.new(StringIO.new("not an image"), "image/png", original_filename: "logo.png")

      patch owner_brand_logo_path, params: { branding: { logo: fake_png } }

      expect(response).to have_http_status(:unprocessable_content)
      ActsAsTenant.with_tenant(tenant) { expect(tenant.reload.branding.logo.blob.id).to eq(original_blob_id) }
    end

    it "does not touch another establishment's logo when it rejects a non-image" do
      other_tenant = create(:tenant, subdomain: "estudio-aurora", name: "Estúdio Aurora")
      other_branding = create(:branding, :with_logo, tenant: other_tenant)
      other_blob_id = ActsAsTenant.with_tenant(other_tenant) { other_branding.logo.blob.id }
      create(:branding, :with_logo, tenant: tenant, accent_hex: "#4F46E5")
      sign_in_owner(owner)
      fake_png = Rack::Test::UploadedFile.new(StringIO.new("not an image"), "image/png", original_filename: "logo.png")

      patch owner_brand_logo_path, params: { branding: { logo: fake_png } }

      expect(response).to have_http_status(:unprocessable_content)
      ActsAsTenant.with_tenant(other_tenant) { expect(other_tenant.branding.reload.logo.blob.id).to eq(other_blob_id) }
    end

    it "rejects an image over the pixel ceiling, keeping the previous logo" do
      branding = create(:branding, :with_logo, tenant: tenant, accent_hex: "#4F46E5")
      original_blob_id = ActsAsTenant.with_tenant(tenant) { branding.logo.blob.id }
      sign_in_owner(owner)
      edge = Branding::LOGO_MAX_PIXELS + 1
      huge_png = Rack::Test::UploadedFile.new(StringIO.new(Vips::Image.black(edge, edge).pngsave_buffer), "image/png", original_filename: "logo.png")

      patch owner_brand_logo_path, params: { branding: { logo: huge_png } }

      expect(response).to have_http_status(:unprocessable_content)
      ActsAsTenant.with_tenant(tenant) { expect(tenant.reload.branding.logo.blob.id).to eq(original_blob_id) }
    end

    it "does not touch another establishment's logo when it rejects an image over the pixel ceiling" do
      other_tenant = create(:tenant, subdomain: "estudio-aurora", name: "Estúdio Aurora")
      other_branding = create(:branding, :with_logo, tenant: other_tenant)
      other_blob_id = ActsAsTenant.with_tenant(other_tenant) { other_branding.logo.blob.id }
      create(:branding, :with_logo, tenant: tenant, accent_hex: "#4F46E5")
      sign_in_owner(owner)
      edge = Branding::LOGO_MAX_PIXELS + 1
      huge_png = Rack::Test::UploadedFile.new(StringIO.new(Vips::Image.black(edge, edge).pngsave_buffer), "image/png", original_filename: "logo.png")

      patch owner_brand_logo_path, params: { branding: { logo: huge_png } }

      expect(response).to have_http_status(:unprocessable_content)
      ActsAsTenant.with_tenant(other_tenant) { expect(other_tenant.branding.reload.logo.blob.id).to eq(other_blob_id) }
    end
  end
end
