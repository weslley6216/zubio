class Branding::LogoFrame
  SCALE_RANGE = 0.5..8.0
  AXIS_RANGE = -1.0..1.0
  SCALE_DEFAULT = 1.0
  AXIS_DEFAULT = 0.0
  HEX_FORMAT = /\A#\h{6}\z/

  def self.normalize(raw)
    source = parse(raw)
    scale = clamp_float(source["scale"], SCALE_RANGE)
    x = clamp_float(source["x"], AXIS_RANGE)
    y = clamp_float(source["y"], AXIS_RANGE)
    background = source["bg"].to_s[HEX_FORMAT]

    return {} if [ scale, x, y, background ].none?

    { "scale" => scale || SCALE_DEFAULT, "x" => x || AXIS_DEFAULT, "y" => y || AXIS_DEFAULT, "bg" => background }.compact
  end

  def self.parse(raw)
    parsed = raw.is_a?(String) ? JSON.parse(raw) : raw
    parsed.is_a?(Hash) ? parsed.stringify_keys : {}
  rescue JSON::ParserError
    {}
  end
  private_class_method :parse

  def self.clamp_float(value, range) = Float(value, exception: false)&.clamp(range)
  private_class_method :clamp_float
end
