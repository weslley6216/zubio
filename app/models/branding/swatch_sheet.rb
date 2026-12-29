class Branding::SwatchSheet
  MAX_COLORS = 24
  SEPARATOR = "-".freeze
  DIGITS = /\A\h{6}\z/
  ROLES = %w[accent_hex background_hex panel].freeze
  PREVIEW_RULE = {
    "accent_hex" => Branding::PreviewSheet.method(:accent_rule),
    "background_hex" => Branding::PreviewSheet.method(:bg_rule),
    "panel" => Branding::PreviewSheet.method(:panel_rule)
  }.freeze

  def self.param(hexes) = hexes.map { |hex| hex.delete_prefix("#").upcase }.join(SEPARATOR)

  def self.for_role(role:, background: nil, extra: nil)
    return nil unless ROLES.include?(role) && (background.blank? || background.match?(Branding::ColorScale::HEX)) &&
      (extra.blank? || extra.match?(Branding::ColorScale::HEX))

    new(role: role, background: background, extra: extra&.upcase)
  end

  def initialize(colors = nil, role: nil, background: nil, extra: nil)
    @role = role
    @extra = extra
    @colors = colors.to_s.split(SEPARATOR).first(MAX_COLORS) unless role
    @tones = Branding::Tones.new(role: role.to_sym, background: background) if role
  end

  def stylesheet
    return role_stylesheet if @role

    @colors.grep(DIGITS).map { |digits| rule("##{digits.upcase}") }.join
  end

  private

  def role_stylesheet
    hexes = @tones.options_by_hue.values.flatten.uniq
    hexes << @extra if @extra && !hexes.include?(@extra)
    hexes.map { |hex| rule(hex) + PREVIEW_RULE.fetch(@role).call(hex) }.join
  end

  def rule(hex) = %([data-swatch="#{hex}"]{background:#{hex};color:#{hex}})
end
