RSpec::Matchers.define :have_legible_accent_roles do
  match do |scale|
    @failures = %i[light dark].flat_map do |surface_theme|
      roles = Branding::Theme.accent_role_variables(scale, surface_theme: surface_theme)
      ink = Branding::ColorScale.new(roles[/--theme-accent-ink:(#\h{6});/, 1])
      soft = Branding::ColorScale.new(roles[/--theme-accent-soft:(#\h{6});/, 1])
      soft_ink = Branding::ColorScale.new(roles[/--theme-accent-soft-ink:(#\h{6});/, 1])
      backgrounds = Branding::NEUTRALS.fetch(surface_theme).values.map { |hex| Branding::ColorScale.new(hex) }

      [
        ("ink #{surface_theme}" if backgrounds.any? { |background| ink.contrast_against(background) < Branding::ColorScale::MIN_CONTRAST }),
        ("soft-ink #{surface_theme}" if soft_ink.contrast_against(soft) < Branding::ColorScale::MIN_CONTRAST)
      ].compact
    end

    @failures.empty?
  end

  failure_message do |scale|
    "expected the accent roles of #{scale.hex} to read, but these did not: #{@failures.join(', ')}"
  end

  failure_message_when_negated do |scale|
    "expected some accent role of #{scale.hex} not to read, but every one did"
  end
end
