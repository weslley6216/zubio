class Branding < ApplicationRecord
  include StylesheetProducer

  acts_as_tenant :tenant

  has_one_attached :logo

  DEFAULT_ACCENT = "#4F46E5"
  DARK_ACCENT_STEP = 400
  NEUTRALS = {
    light: { "canvas" => "#f4f6f8", "surface" => "#ffffff", "surface-2" => "#f8fafb", "surface-3" => "#eef2f5" }.freeze,
    dark: { "canvas" => "#0b1117", "surface" => "#141e27", "surface-2" => "#18242e", "surface-3" => "#1f2c37" }.freeze
  }.freeze
  ON_NEUTRAL_STEPS = { light: [ 600, 700, 800, 900 ], dark: [ 400, 300, 200, 100, 50 ] }.freeze
  SOFT_STEP = { light: 50, dark: 900 }.freeze
  ON_SOFT_STEPS = { light: [ 700, 800, 900 ], dark: [ 300, 200, 100, 50 ] }.freeze
  ICON_SIZES = [ [ 192, "any" ], [ 512, "any" ], [ 512, "maskable" ] ].freeze
  INVITE_ICON_SIZE = 192
  APPLE_TOUCH_ICON_SIZE = 180
  OPAQUE_BACKGROUND = [ 255, 255, 255 ].freeze
  OWNER_ICON_SIZES = [ [ 192, "any" ], [ 512, "any" ], [ 512, "maskable" ] ].freeze
  OWNER_APPLE_TOUCH_SIZE = 180
  OWNER_ICON_VARIANTS = (OWNER_ICON_SIZES + [ [ OWNER_APPLE_TOUCH_SIZE, "apple" ] ]).freeze
  OWNER_BADGE_SIDE_RATIO = 24 / 52.0
  OWNER_BADGE_INSET_RATIO = 2 / 52.0
  OWNER_BADGE_RING_RATIO = 2 / 24.0
  OWNER_BADGE_RADIUS_RATIO = 8 / 24.0
  OWNER_BADGE_GLYPH_RATIO = 0.62
  BADGE_GLYPH_PATH = Rails.root.join("app/assets/images/pwa/calendar-badge.png").freeze
  STARTUP_IMAGE_DEVICES = [
    { width: 440, height: 956, ratio: 3 },
    { width: 402, height: 874, ratio: 3 },
    { width: 420, height: 912, ratio: 3 },
    { width: 430, height: 932, ratio: 3 },
    { width: 393, height: 852, ratio: 3 },
    { width: 390, height: 844, ratio: 3 },
    { width: 428, height: 926, ratio: 3 },
    { width: 375, height: 812, ratio: 3 },
    { width: 414, height: 896, ratio: 3 },
    { width: 414, height: 896, ratio: 2 },
    { width: 414, height: 736, ratio: 3 },
    { width: 375, height: 667, ratio: 2 }
  ].freeze
  STARTUP_LOGO_RADIUS_RATIO = 31 / 132.0
  ARTWORK_VERSION = 2
  SOCIAL_IMAGE_SIZE = 512
  EMBLEM_LOGO_SIZE = 128
  LOGO_CONTENT_TYPES = %w[image/png image/jpeg image/webp].freeze
  LOGO_MAX_BYTES = 5.megabytes
  LOGO_MAX_PIXELS = 4096
  INVALID_IMAGE_MESSAGE = "não é uma imagem válida".freeze
  OVERSIZED_IMAGE_MESSAGE = "excede as dimensões máximas de #{LOGO_MAX_PIXELS}×#{LOGO_MAX_PIXELS} pixels".freeze
  CONTRAST_MESSAGE = "deixa o texto difícil de ler".freeze
  STANDS_OUT_MESSAGE = "não aparece sobre o fundo escolhido".freeze
  INVISIBLE_CARDS_MESSAGE = "deixa os cartões da página invisíveis".freeze
  CUSTOM_COLOR_CHOICE = "custom".freeze
  FOLLOW_BRAND_CHOICE = "brand".freeze
  PANEL_ROOT = "html:has(>body[data-panel])".freeze

  validates :accent_hex, presence: true, format: { with: ColorScale::HEX }
  validates :background_hex, format: { with: ColorScale::HEX }, allow_blank: true
  validates :panel_color, format: { with: ColorScale::HEX }, allow_nil: true
  validate :accent_hex_meets_contrast_minimum
  validate :background_hex_meets_contrast_minimum
  validate :panel_color_meets_contrast_minimum, if: -> { will_save_change_to_panel_color? }
  validate :accent_hex_stands_out_on_background, if: -> { will_save_change_to_accent_hex? || will_save_change_to_background_hex? }
  validate :background_hex_separates_card, if: -> { will_save_change_to_background_hex? }
  validate :logo_meets_upload_constraints

  def self.platform_default
    ActsAsTenant.without_tenant { new(accent_hex: DEFAULT_ACCENT) }
  end

  def self.resolve_color(choice, custom)
    (choice == CUSTOM_COLOR_CHOICE ? custom : choice).presence
  end

  def self.ramp_variables(prefix, scale)
    ramp = scale.tokens.map { |step, value| "--#{prefix}-#{step}:#{value};" }.join
    dark_accent = ColorScale.new(scale.tokens[DARK_ACCENT_STEP])
    roles = NEUTRALS.each_key.map { |theme| role_variables(prefix, scale, theme) }.join

    "#{ramp}--on-#{prefix}:#{scale.foreground};--on-#{prefix}-#{DARK_ACCENT_STEP}:#{dark_accent.foreground};#{roles}"
  end

  def self.ink_step(scale, theme)
    scale.first_step_reaching(ColorScale::MIN_CONTRAST, steps: ON_NEUTRAL_STEPS.fetch(theme), against: NEUTRALS.fetch(theme).values)
  end

  def self.mark_step(scale, theme)
    scale.first_step_reaching(ColorScale::MIN_NON_TEXT_CONTRAST, steps: ON_NEUTRAL_STEPS.fetch(theme), against: NEUTRALS.fetch(theme).values)
  end

  def self.action_scale(scale, theme)
    surface = NEUTRALS.fetch(theme).fetch("surface")
    step = scale.first_step_reaching(ColorScale::MIN_NON_TEXT_CONTRAST, steps: [ 600, *ON_NEUTRAL_STEPS.fetch(theme) ].uniq, against: [ surface ])

    ColorScale.new(scale.tokens.fetch(step))
  end

  def self.role_variables(prefix, scale, theme)
    soft_step = SOFT_STEP.fetch(theme)
    steps = {
      "ink" => ink_step(scale, theme),
      "mark" => mark_step(scale, theme),
      "soft" => soft_step,
      "soft-ink" => scale.first_step_reaching(ColorScale::MIN_CONTRAST, steps: ON_SOFT_STEPS.fetch(theme), against: [ scale.tokens.fetch(soft_step) ])
    }

    steps.map { |role, step| "--#{prefix}-#{role}-#{theme}:#{scale.tokens.fetch(step)};" }.join
  end

  def self.action_variables(scale)
    action = action_scale(scale, :light)

    "--brand-600:#{action.hex};--on-brand:#{action.foreground};"
  end

  def color_scale
    @color_scale ||= ColorScale.new(hex?(accent_hex) ? accent_hex : DEFAULT_ACCENT)
  end

  def panel_scale
    hex?(panel_color) ? ColorScale.new(panel_color) : color_scale
  end

  def light_ink
    color_scale.tokens.fetch(self.class.ink_step(color_scale, :light))
  end

  def theme
    Theme.new(background: (background_hex if hex?(background_hex)), accent: color_scale.hex)
  end

  def css_variables
    self.class.ramp_variables("brand", color_scale) + theme.css_variables
  end

  def stylesheet
    ":root{#{css_variables}}#{panel_block}"
  end

  def panel_theme_colors
    { light: PanelPalette::PRODUCT_NEUTRALS.fetch(:light).fetch("surface"),
      dark: PanelPalette::PRODUCT_NEUTRALS.fetch(:dark).fetch("surface") }
  end

  def icon_variants
    return [] unless logo.attached?

    ICON_SIZES.map do |size, purpose|
      {
        variant: square_logo_variant(size),
        sizes: "#{size}x#{size}",
        purpose: purpose
      }
    end
  end

  def social_image_variant
    return unless logo.attached?

    square_logo_variant(SOCIAL_IMAGE_SIZE)
  end

  def header_logo
    return unless logo_stored?

    square_logo_variant(EMBLEM_LOGO_SIZE)
  end

  def invite_icon
    return unless logo_stored?

    square_logo_variant(INVITE_ICON_SIZE)
  end

  def apple_touch_icon
    return unless logo_stored?

    logo.variant(resize_to_fill: [ APPLE_TOUCH_ICON_SIZE, APPLE_TOUCH_ICON_SIZE ], format: :jpeg, saver: { background: OPAQUE_BACKGROUND, Q: 90 })
  end

  def has_owner_badge?
    logo_stored?
  end

  def owner_app_icon(size:, purpose:)
    return nil unless has_owner_badge?

    image = compose_owner_icon(size)

    if purpose == "apple"
      { data: image.flatten(background: OPAQUE_BACKGROUND).jpegsave_buffer(Q: 90), content_type: "image/jpeg" }
    else
      { data: image.pngsave_buffer, content_type: "image/png" }
    end
  end

  def owner_icon_digest
    artwork_digest(panel_scale.hex)
  end

  def startup_image_digest
    artwork_digest(panel_scale.hex, color_scale.hex, *startup_palette.colors.values, tenant&.name)
  end

  def client_startup_image(**device)
    startup_image(**device, title: tenant&.name)
  end

  def owner_startup_image(**device)
    badge = owner_badge(StartupImage.badge_size(**device.slice(:width, :ratio)))

    startup_image(**device, title: Tenant::OWNER_MANIFEST_SHORT_NAME, title_size: StartupImage::OWNER_TITLE_SIZE, subtitle: tenant&.name, badge: badge)
  end

  private

  def logo_stored?
    logo.attached? && logo.blob.persisted?
  end

  def artwork_digest(*drawn)
    logo_key = logo.blob.key if logo_stored?

    Digest::SHA256.hexdigest([ ARTWORK_VERSION, tenant_id, logo_key, *drawn ].to_json).first(16)
  end

  def logo_bytes
    @logo_bytes ||= {}
    @logo_bytes[logo.blob.key] ||= logo.download
  end

  def square_logo_image(size)
    resized = without_colour_profile(Vips::Image.thumbnail_buffer(logo_bytes, size, height: size, crop: :centre, export_profile: "srgb"))
    resized.has_alpha? ? resized : resized.bandjoin(255)
  end

  def without_colour_profile(image)
    return image unless image.get_fields.include?("icc-profile-data")

    image.mutate { |mutable| mutable.remove!("icc-profile-data") }
  end

  def startup_logo(size)
    drawn = [ logo.blob.key, size ]
    return @startup_logo.last if @startup_logo&.first == drawn

    @startup_logo = [ drawn, rounded_logo_image(size).copy_memory ]
    @startup_logo.last
  end

  def initial_tile(side)
    tile = rounded_tile(side, side * STARTUP_LOGO_RADIUS_RATIO, hex_rgb(color_scale.hex))
    letter = tenant&.initial
    return tile unless letter

    mask = StartupImage.initial_mask(letter, side:)
    glyph = (Vips::Image.black(mask.width, mask.height, bands: 3) + hex_rgb(color_scale.foreground)).cast(:uchar).copy(interpretation: :srgb).bandjoin(mask)
    tile.composite2(glyph, "over", x: ((side - mask.width) / 2.0).round, y: ((side - mask.height) / 2.0).round)
  end

  def rounded_logo_image(size)
    square = square_logo_image(size)
    alpha = (square.extract_band(square.bands - 1) * corner_coverage(size, size * STARTUP_LOGO_RADIUS_RATIO)).round(:rint).cast(:uchar)

    square.extract_band(0, n: square.bands - 1).bandjoin(alpha)
  end

  def corner_coverage(side, radius)
    coverage = (corner_distance(side, radius) * -1) + radius + 0.5
    capped = (coverage > 1).ifthenelse(1, coverage)

    (capped < 0).ifthenelse(0, capped)
  end

  def corner_distance(side, radius)
    offset = (Vips::Image.xyz(side, side) - ((side - 1) / 2.0)).abs - ((side / 2.0) - radius)
    beyond_corner = (offset > 0).ifthenelse(offset, 0)

    ((beyond_corner[0]**2) + (beyond_corner[1]**2))**0.5
  end

  def compose_owner_icon(size)
    badge = owner_badge((size * OWNER_BADGE_SIDE_RATIO).round)
    offset = size - (size * OWNER_BADGE_INSET_RATIO).round - badge.width

    square_logo_image(size).composite2(badge, "over", x: offset, y: offset)
  end

  def startup_image(width:, ratio:, **options)
    side = StartupImage.logo_size(width:, ratio:)
    logo_image = logo_stored? ? startup_logo(side) : initial_tile(side)
    image = StartupImage.new(width:, ratio:, logo: logo_image, **startup_palette.colors, **options)

    { data: image.to_png, content_type: "image/png" }
  end

  def startup_palette = StartupPalette.new(ColorScale.new(theme.background))

  def owner_badge(side)
    ring = (side * OWNER_BADGE_RING_RATIO).round
    radius = side * OWNER_BADGE_RADIUS_RATIO
    glyph_size = (side * OWNER_BADGE_GLYPH_RATIO).round
    glyph_offset = ((side - glyph_size) / 2.0).round

    rounded_tile(side, radius, OPAQUE_BACKGROUND)
      .composite2(rounded_tile(side - (2 * ring), radius - ring, hex_rgb(panel_scale.hex)), "over", x: ring, y: ring)
      .composite2(owner_badge_glyph(glyph_size), "over", x: glyph_offset, y: glyph_offset)
  end

  def rounded_tile(side, radius, rgb)
    color = (Vips::Image.black(side, side, bands: 3) + rgb).cast(:uchar).copy(interpretation: :srgb)

    color.bandjoin((corner_coverage(side, radius) * 255).round(:rint).cast(:uchar))
  end

  def owner_badge_glyph(size)
    source = Vips::Image.new_from_file(BADGE_GLYPH_PATH.to_s)
    resized = source.thumbnail_image(size, height: size, size: :force)
    alpha = resized.extract_band(3)

    color = (Vips::Image.black(size, size, bands: 3) + hex_rgb(panel_scale.foreground)).cast(:uchar).copy(interpretation: :srgb)
    color.bandjoin(alpha)
  end

  def hex_rgb(hex) = hex.delete("#").scan(/../).map { |channel| channel.to_i(16) }

  def panel_block
    scale = panel_scale
    light_action = Theme.accent_action(scale, surface_theme: :light)
    dark_action = Theme.accent_action(scale, surface_theme: :dark)
    base = product_neutrals(:light) +
      self.class.ramp_variables("brand", scale) +
      self.class.action_variables(scale) +
      Theme.accent_role_variables(scale, surface_theme: :light) +
      "--theme-accent:#{light_action.hex};--theme-on-accent:#{light_action.foreground};" \
      "--panel:#{scale.hex};--on-panel:#{scale.foreground};" \
      "--panel-emblem:var(--brand-accent);--on-panel-emblem:var(--on-brand-accent);" \
      "--panel-bar:var(--surface);--on-panel-bar:var(--ink);" \
      "--panel-mark:#{self.class.action_scale(scale, :light).hex};" \
      "--panel-bar-line:3px solid var(--panel-mark);" \
      "--panel-control-line:var(--line);"
    dark = product_neutrals(:dark) +
      "--brand-600:#{scale.hex};--on-brand:#{scale.foreground};" +
      Theme.accent_role_variables(scale, surface_theme: :dark) +
      "--theme-accent:#{dark_action.hex};--theme-on-accent:#{dark_action.foreground};" \
      "--panel-mark:#{self.class.action_scale(scale, :dark).hex};"

    %(#{PANEL_ROOT}{#{base}}) +
      %(@media (prefers-color-scheme: dark){#{PANEL_ROOT}:not([data-theme="light"]){#{dark}}}) +
      %(#{PANEL_ROOT}[data-theme="dark"]{#{dark}})
  end

  def product_neutrals(theme)
    PanelPalette::PRODUCT_NEUTRALS.fetch(theme).map { |name, hex| "--#{name}:#{hex};" }.join
  end

  def hex?(value) = value.present? && value.match?(ColorScale::HEX)

  def square_logo_variant(size)
    logo.variant(resize_to_fill: [ size, size ], format: :png)
  end

  def accent_hex_meets_contrast_minimum = validate_contrast(:accent_hex)

  def background_hex_meets_contrast_minimum = validate_contrast(:background_hex)

  def accent_hex_stands_out_on_background
    return unless hex?(accent_hex)
    return if background_hex.present? && !hex?(background_hex)
    return if Tones.new(role: :accent_hex, background: background_hex).stands_out?(accent_hex)

    errors.add(:accent_hex, STANDS_OUT_MESSAGE)
  end

  def panel_color_meets_contrast_minimum
    return unless hex?(panel_color)
    return if Tones.new(role: :panel).valid?(panel_color)

    errors.add(:panel_color, CONTRAST_MESSAGE)
  end

  def background_hex_separates_card
    return unless hex?(background_hex)
    return if Tones.new(role: :background_hex).separates_card?(background_hex)

    errors.add(:background_hex, INVISIBLE_CARDS_MESSAGE)
  end

  def validate_contrast(attribute)
    value = public_send(attribute)
    return unless hex?(value)
    return if Tones.new(role: attribute).text_legible?(value)

    errors.add(attribute, CONTRAST_MESSAGE)
  end

  def logo_meets_upload_constraints
    return unless logo.attached?

    supported_type = logo.blob.content_type.in?(LOGO_CONTENT_TYPES)
    within_size = logo.blob.byte_size <= LOGO_MAX_BYTES
    errors.add(:logo, "tipo de arquivo não suportado (use PNG, JPEG ou WEBP)") unless supported_type
    errors.add(:logo, "excede o tamanho máximo de 5MB") unless within_size
    validate_logo_image if supported_type && within_size
  end

  def validate_logo_image
    change = attachment_changes["logo"]
    return unless change

    bytes = change.attachable.is_a?(String) ? logo.blob.download : logo_upload_bytes(change.attachable)
    image = Vips::Image.new_from_buffer(bytes, "", access: :sequential, fail_on: :error)
    if image.width > LOGO_MAX_PIXELS || image.height > LOGO_MAX_PIXELS
      errors.add(:logo, OVERSIZED_IMAGE_MESSAGE)
    else
      image.avg
    end
  rescue Vips::Error
    errors.add(:logo, INVALID_IMAGE_MESSAGE)
  end

  def logo_upload_bytes(attachable)
    io = attachable.is_a?(Hash) ? attachable[:io] : attachable
    io.rewind
    io.read
  ensure
    io&.rewind
  end
end
