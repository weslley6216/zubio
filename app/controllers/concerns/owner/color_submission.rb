module Owner::ColorSubmission
  extend ActiveSupport::Concern

  private

  def submitted_colors
    @submitted_colors ||= params.require(:branding).permit(:accent_hex, :accent_hex_custom, :background_hex, :background_hex_custom)
  end

  def color_attrs
    resolved_color(:accent_hex).merge(resolved_color(:background_hex))
  end

  def resolved_color(attribute)
    return {} unless submitted_colors.key?(attribute)

    { attribute => Branding.resolve_color(submitted_colors[attribute], submitted_colors[:"#{attribute}_custom"]) }
  end
end
