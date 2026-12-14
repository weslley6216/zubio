FactoryBot.define do
  factory :branding do
    initialize_with { ActsAsTenant.with_tenant(tenant) { new(tenant: tenant) } }
    to_create { |branding| ActsAsTenant.with_tenant(branding.tenant) { branding.save! } }

    tenant
    brand_600 { "#4F46E5" }

    trait :with_secondary do
      brand_secondary_600 { "#1E60C4" }
    end

    trait :with_background do
      brand_background { "#16324A" }
      brand_600 { "#F0617A" }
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
  end
end
