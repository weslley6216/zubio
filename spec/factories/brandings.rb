FactoryBot.define do
  factory :branding do
    initialize_with { ActsAsTenant.with_tenant(tenant) { new(tenant: tenant) } }
    to_create { |branding| ActsAsTenant.with_tenant(branding.tenant) { branding.save! } }

    tenant
    accent_hex { "#4F46E5" }

    trait :with_background do
      background_hex { "#16324A" }
      accent_hex { "#F0617A" }
    end

    trait :with_panel_color do
      panel_color { "#1D4ED8" }
    end

    trait :with_logo do
      after(:build) do |branding|
        branding.logo.attach(
          io: File.open(Rails.root.join("spec/fixtures/files/logo.png")),
          filename: "logo.png",
          content_type: "image/png"
        )
      end
    end

    trait :with_wide_logo do
      after(:build) do |branding|
        branding.logo.attach(
          io: File.open(Rails.root.join("spec/fixtures/files/logo-wide.png")),
          filename: "logo-wide.png",
          content_type: "image/png"
        )
      end
    end

    trait :with_logo_source do
      after(:build) do |branding|
        branding.logo_source.attach(
          io: File.open(Rails.root.join("spec/fixtures/files/logo-wide.png")),
          filename: "logo-wide.png",
          content_type: "image/png"
        )
      end
    end

    trait :with_logo_frame do
      logo_frame { { "scale" => 1.4, "x" => 0.0, "y" => 0.0, "bg" => "#ffffff" } }
    end
  end
end
