require "rails_helper"

RSpec.describe Components::Owner::BrandQuestion::Logo, type: :component do
  let(:tenant) { build(:tenant, name: "Barbearia do Zé") }

  it "asks only about the logo, with its own title and subtitle" do
    html = described_class.new(tenant: tenant, branding: build(:branding, tenant: tenant)).call

    expect(html).to include(described_class::TITLE)
    expect(html).to include(described_class::SUBTITLE)
  end

  it "shows the initial and both the gallery and the camera action when there is no logo" do
    html = described_class.new(tenant: tenant, branding: build(:branding, tenant: tenant)).call

    expect(html).to include(">B</span>")
    expect(html).to include("bg-(--theme-accent-vivid)")
    expect(html).to include(described_class::GALLERY_LABEL)
    expect(html).to include(described_class::CAMERA_LABEL)
    expect(html).to include(%(capture="environment"))
  end

  it "points every picker at the same field, restricted to the accepted types" do
    html = described_class.new(tenant: tenant, branding: build(:branding, tenant: tenant)).call

    expect(html.scan(%(name="branding[logo]")).size).to eq(3)
    expect(html).to include(%(accept="#{Branding::LOGO_CONTENT_TYPES.join(',')}"))
  end

  it "reads the size limit from the constant, not a hardcoded number" do
    html = described_class.new(tenant: tenant, branding: build(:branding, tenant: tenant)).call

    expect(html).to include("#{Branding::LOGO_MAX_BYTES / 1.megabyte} MB")
  end

  it "wires direct upload and a signed-id field when asked to" do
    rendered = render_phlex(described_class.new(tenant: tenant, branding: build(:branding, tenant: tenant),
      direct_upload_url: "/rails/active_storage/direct_uploads"))

    expect(rendered).to include(%(data-logo-url-value="/rails/active_storage/direct_uploads"))
    expect(rendered).to include(%(data-logo-target="signedId"))
  end

  it "keeps the plain multipart field outside onboarding" do
    rendered = described_class.new(tenant: tenant, branding: build(:branding, tenant: tenant)).call

    expect(rendered).to include(%(name="branding[logo]"))
    expect(rendered).not_to include("logo-url-value")
  end

  it "carries the size and type limits for client-side validation as data attributes" do
    rendered = Nokogiri::HTML5.fragment(
      render_phlex(described_class.new(tenant: tenant, branding: build(:branding, tenant: tenant),
        direct_upload_url: "/rails/active_storage/direct_uploads", onboarding: true))
    )

    root = rendered.at_css("[data-controller='logo']")
    expect(root["data-logo-max-bytes-value"]).to eq(Branding::LOGO_MAX_BYTES.to_s)
    expect(root["data-logo-content-types-value"]).to eq(Branding::LOGO_CONTENT_TYPES.to_json)
  end

  it "describes the preview image for assistive technology in the onboarding variant" do
    html = described_class.new(tenant: tenant, branding: build(:branding, tenant: tenant), onboarding: true).call

    expect(Nokogiri::HTML5.fragment(html).at_css("img[data-logo-target='preview']")["alt"]).to eq(described_class::PREVIEW_ALT)
  end

  it "describes the preview image for assistive technology in the settings variant" do
    html = described_class.new(tenant: tenant, branding: build(:branding, tenant: tenant)).call

    expect(Nokogiri::HTML5.fragment(html).at_css("img[data-logo-target='preview']")["alt"]).to eq(described_class::PREVIEW_ALT)
  end

  it "states the format and size rule in the onboarding variant too" do
    html = described_class.new(tenant: tenant, branding: build(:branding, tenant: tenant), onboarding: true).call

    expect(html).to include("#{Branding::LOGO_MAX_BYTES / 1.megabyte} MB")
  end

  it "offers gallery and camera and explains the initial in the onboarding variant" do
    html = described_class.new(tenant: tenant, branding: build(:branding, tenant: tenant), onboarding: true).call

    expect(html).to include(described_class::GALLERY_LABEL)
    expect(html).to include(described_class::CAMERA_LABEL)
    expect(html).to include(described_class::NO_LOGO_LABEL)
  end

  it "sizes the onboarding title to 26px" do
    document = Nokogiri::HTML5.fragment(described_class.new(tenant: tenant, branding: build(:branding, tenant: tenant), onboarding: true).call)

    expect(document.at_css("h1")["class"]).to include("text-[26px]")
  end

  it "exposes the blob proxy path for the draft restore in the onboarding variant" do
    rendered = Nokogiri::HTML5.fragment(
      render_phlex(described_class.new(tenant: tenant, branding: build(:branding, tenant: tenant),
        direct_upload_url: "/rails/active_storage/direct_uploads", onboarding: true))
    )

    root = rendered.at_css("[data-controller='logo']")
    expect(root["data-logo-blob-path-value"]).to include("/rails/active_storage/blobs/proxy/")
  end

  it "offers Ajustar next to Trocar imagem when a logo is attached (onboarding)" do
    branding = create(:branding, :with_logo, tenant: tenant)
    allow(branding).to receive(:header_logo).and_return(nil)

    html = ApplicationController.render(described_class.new(tenant: tenant, branding: branding, onboarding: true), layout: false)

    expect(html).to include(%(data-icon="frame"))
    expect(html).to include("Ajustar")
    expect(html).to include(described_class::CHANGE_LABEL)
    expect(html).to include(%(data-action="logo#edit"))
  end

  it "shows the stored logo and how it appears on the page and in the app in settings" do
    branding = create(:branding, :with_logo, tenant: tenant)

    html = ApplicationController.render(described_class.new(tenant: tenant, branding: branding), layout: false)

    document = Nokogiri::HTML5.fragment(html)
    preview = document.at_css("img[data-logo-target='preview']")
    expect(preview["src"]).to include("/rails/active_storage/blobs/proxy/")
    expect(preview["hidden"]).to be_nil
    expect(document.css("[data-logo-appearance] img").map { |image| image["src"] }).to eq([ preview["src"] ] * 2)
    expect(document.at_css("[data-logo-appearance]").text).to include("Página pública", "Ícone do app")
  end

  it "reopens the original when it was kept, and the current square when it was not" do
    with_source = create(:branding, :with_logo, :with_logo_source, tenant: create(:tenant))
    legacy = create(:branding, :with_logo, tenant: tenant)

    roots = [ with_source, legacy ].map do |branding|
      Nokogiri::HTML5.fragment(ApplicationController.render(described_class.new(tenant: tenant, branding: branding), layout: false)).at_css("[data-controller='logo']")
    end

    expect(roots.map { |root| root["data-logo-stored-url-value"].split("/").last }).to eq([ "logo-wide.png", "logo.png" ])
    expect(roots.first["data-logo-stored-source-value"]).not_to eq(roots.last["data-logo-stored-source-value"])
  end

  it "shows why the original was refused" do
    branding = build(:branding, tenant: tenant)
    branding.errors.add(:logo_source, Branding::INVALID_IMAGE_MESSAGE)

    html = described_class.new(tenant: tenant, branding: branding).call

    expect(html).to include(Branding::INVALID_IMAGE_MESSAGE)
  end

  it "wires a source signed-id field and a frame field under direct upload" do
    branding = create(:branding, :with_logo_source, tenant: tenant, logo_frame: '{"scale":1.5,"x":0,"y":0}')

    rendered = render_phlex(described_class.new(tenant: tenant, branding: branding,
      direct_upload_url: "/rails/active_storage/direct_uploads"))

    expect(rendered).to include(%(data-logo-target="sourceSignedId"))
    document = Nokogiri::HTML5.fragment(rendered)
    expect(document.at_css("[data-logo-target='frame']")["value"]).to eq(branding.logo_frame.to_json)
  end

  it "wires a hidden logo_source file input in settings multipart mode" do
    rendered = described_class.new(tenant: tenant, branding: build(:branding, tenant: tenant)).call

    expect(rendered).to include(%(name="branding[logo_source]"))
    expect(rendered).to include(%(name="branding[logo_frame]"))
  end

  it "renders the cropper markup with its controller and targets" do
    html = described_class.new(tenant: tenant, branding: build(:branding, tenant: tenant)).call

    expect(html).to include(%(data-controller="logo-crop"))
    expect(html).to include("Enquadrar logo")
    expect(html).to include("Cancelar")
    expect(html).to include("Usar logo")
  end

  it "gives the onboarding gallery and camera buttons their own centered width" do
    document = Nokogiri::HTML5.fragment(described_class.new(tenant: tenant, branding: build(:branding, tenant: tenant), onboarding: true).call)

    gallery = document.css("label").find { |node| node.text.include?(described_class::GALLERY_LABEL) }
    expect(gallery["class"]).not_to include("w-full")
    expect(gallery["class"]).to include("px-4")
    expect(gallery["class"]).to include("rounded-[10px]")
    expect(gallery.parent["class"]).not_to include("w-full")
  end
end
