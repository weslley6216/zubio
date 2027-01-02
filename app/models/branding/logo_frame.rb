class Branding::LogoFrame
  SCALE_RANGE = 1.0..8.0
  AXIS_RANGE = -1.0..1.0
  SCALE_DEFAULT = 1.0
  AXIS_DEFAULT = 0.0
  HEX_FORMAT = /\A#\h{6}\z/

  def self.normalize(raw)
    source = parse(raw)
    scale = clamp_float(fetch(source, "scale"), SCALE_RANGE)
    x = clamp_float(fetch(source, "x"), AXIS_RANGE)
    y = clamp_float(fetch(source, "y"), AXIS_RANGE)
    background = fetch(source, "bg")
    background = nil unless background.is_a?(String) && background.match?(HEX_FORMAT)

    return {} if scale.nil? && x.nil? && y.nil? && background.nil?

    frame = { "scale" => scale || SCALE_DEFAULT, "x" => x || AXIS_DEFAULT, "y" => y || AXIS_DEFAULT }
    frame["bg"] = background if background

    frame
  end

  def self.parse(raw)
    case raw
    when Hash then raw
    when String
      return {} if raw.blank?

      JSON.parse(raw)
    else
      {}
    end
  rescue JSON::ParserError
    {}
  end
  private_class_method :parse

  def self.fetch(source, key) = source[key] || source[key.to_sym]
  private_class_method :fetch

  def self.clamp_float(value, range)
    return nil if value.nil?

    Float(value, exception: false)&.clamp(range)
  end
  private_class_method :clamp_float
end
