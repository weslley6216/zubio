class Owner::BrandColorCombosController < Owner::BaseController
  skip_before_action :enforce_onboarding_gate

  CACHE_WINDOW = 365.days

  def show
    expires_in(CACHE_WINDOW, public: true)
    render Components::Form::ColorCombos.new(combos: Branding::Combos.new(brand: brand_param).to_a)
  end

  private

  def brand_param = (params[:brand] if params[:brand].to_s.match?(Branding::ColorScale::HEX))
end
