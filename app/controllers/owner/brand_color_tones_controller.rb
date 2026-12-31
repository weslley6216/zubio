class Owner::BrandColorTonesController < Owner::BaseController
  skip_before_action :enforce_onboarding_gate

  CACHE_WINDOW = 365.days

  def show
    return head :not_found unless valid_role? && valid_background?
    return head :not_found unless (hex = hex_param)

    tones = Branding::Tones.new(role: role.to_sym, background: background)

    expires_in(CACHE_WINDOW, public: true)
    render Components::Form::ColorTones.new(role: role, background: background, board: tones.board(hex))
  end

  def accent
    return head :not_found unless valid_background?
    return head :not_found if params[:selected].present? && selected_param.nil?
    return head :not_found if params[:in_use].present? && in_use_param.nil?

    suggestions = Branding::Palette.accent_suggestions(background: background)
    slot = selected_param && Branding::Palette::ACCENTS.index(selected_param.upcase)
    in_use = in_use_param && Branding::Tones.new(role: :accent_hex, background: background).nearest_valid(in_use_param)
    selected = in_use || (slot && suggestions[slot])

    expires_in(CACHE_WINDOW, public: true)
    render Components::Form::AccentSwatches.new(tones: suggestions, selected: selected, in_use: in_use,
      advise: suggestions != Branding::Palette::ACCENTS, background: background, choice: in_use_param || selected_param)
  end

  private

  def valid_role? = Branding::Tones::ROLES.include?(params[:role])

  def role = params[:role]

  def valid_background? = params[:bg].blank? || params[:bg].match?(Branding::ColorScale::HEX)

  def background = params[:bg].presence

  def hex_param
    params[:hex] if params[:hex].to_s.match?(Branding::ColorScale::HEX)
  end

  def selected_param
    params[:selected] if params[:selected].to_s.match?(Branding::ColorScale::HEX)
  end

  def in_use_param
    params[:in_use] if params[:in_use].to_s.match?(Branding::ColorScale::HEX)
  end
end
