class Views::Mailers::Owner::Layout < Views::Mailers::Base
  CONTAINER_STYLE = "max-width:600px;width:100%;background:#f8fafb;border-radius:16px;overflow:hidden;color:#0e1a24;".freeze
  BAND_CELL_STYLE = "padding:34px 20px 20px;text-align:center;".freeze
  EMBLEM_CELL_STYLE = "width:56px;height:56px;margin:0 auto 14px;border-radius:14px;background:#ffffff;".freeze
  EMBLEM_LOGO_CELL_STYLE = "#{EMBLEM_CELL_STYLE}padding:6px;box-sizing:border-box;".freeze
  EMBLEM_LOGO_STYLE = "display:block;width:44px;height:44px;border-radius:9px;".freeze
  BAND_TITLE_STYLE = "font-size:22px;font-weight:800;letter-spacing:-0.02em;".freeze
  CONTENT_CELL_STYLE = "padding:0 20px 24px;".freeze
  CARD_STYLE = "padding:20px;background:#ffffff;border:1px solid #e4eaef;border-radius:16px;box-shadow:0 4px 14px rgba(14,26,36,0.07);".freeze
  PARAGRAPH_STYLE = "margin:0;font-size:15px;line-height:1.55;".freeze
  BUTTON_TABLE_STYLE = "margin-top:14px;".freeze
  SECONDARY_BUTTON_TABLE_STYLE = "margin-top:10px;".freeze
  SECONDARY_BUTTON_STYLE = "display:block;padding:13px 16px;border-radius:10px;text-align:center;font-size:15px;font-weight:700;text-decoration:none;" \
    "background:#ffffff;color:#0e1a24;border:1px solid #cfd9e1;".freeze
  NOTE_STYLE = "margin-top:16px;font-size:13px;line-height:1.55;color:#68798a;text-align:center;text-wrap:pretty;".freeze
  DIVIDER_STYLE = "height:1px;background:#e4eaef;margin-top:16px;".freeze
  FOOTER_STYLE = "margin-top:16px;font-size:11px;color:#68798a;text-align:center;".freeze
  FOOTER_NOTE_STYLE = "font-size:12px;color:#68798a;".freeze
  FOOTER_ZUBIO_STYLE = "font-size:11px;color:#68798a;margin-top:12px;".freeze
  FOOTER_TEXT = "Zubio".freeze

  private

  def preheader_text = raise NotImplementedError

  def band_theme = raise NotImplementedError

  def band_letter = raise NotImplementedError

  def band_logo = raise NotImplementedError

  def band_title = raise NotImplementedError

  def band_subtitle = raise NotImplementedError

  def render_card_area = raise NotImplementedError

  def note_text = raise NotImplementedError

  def footer_note = nil

  def render_message
    table(**TABLE_ATTRS, width: "600", style: CONTAINER_STYLE) do
      tr { render_band }
      tr { td(style: content_cell_style) { render_content } }
    end
  end

  def render_band
    td(style: band_style, data: { band: true }) do
      render_band_emblem
      div(style: BAND_TITLE_STYLE) { band_title }
      div(style: band_subtitle_style) { band_subtitle }
    end
  end

  def band_style = "background:#{band_tok('accent')};color:#{band_tok('on-accent')};#{BAND_CELL_STYLE}"

  def band_subtitle_style = "margin-top:5px;font-size:14px;color:#{band_tok('on-accent')};"

  def band_tok(name) = band_theme.tokens.fetch(name)

  def render_band_emblem
    logo = band_logo

    div(style: logo ? EMBLEM_LOGO_CELL_STYLE : EMBLEM_CELL_STYLE) do
      if logo
        img(src: logo, alt: band_title, width: 44, height: 44, style: EMBLEM_LOGO_STYLE, data: { brand_logo: true })
      else
        span(style: band_initial_style, data: { brand_initial: true }) { band_letter }
      end
    end
  end

  def band_initial_style = "color:#{band_tok('focus')};font-size:26px;font-weight:800;line-height:56px;text-align:center;"

  def content_cell_style
    "#{CONTENT_CELL_STYLE}background-image:linear-gradient(to bottom, #{band_tok('accent')} 0, #{band_tok('accent')} 24px, transparent 24px);"
  end

  def render_content
    render_card_area
    render_note if note_text
    render_divider
    render_footer
  end

  def render_card(&block)
    table(**TABLE_ATTRS, width: "100%") do
      tr { td(style: CARD_STYLE, &block) }
    end
  end

  def render_paragraph(text) = p(style: PARAGRAPH_STYLE) { text }

  def render_primary_button(label:, href:, weight: 800, border: nil, table_style: BUTTON_TABLE_STYLE)
    table(**TABLE_ATTRS, width: "100%", style: table_style) do
      tr { td { a(href: href, style: button_style(weight, border), data: { primary_button: true }) { label } } }
    end
  end

  def button_style(weight, border = nil)
    style = "display:block;padding:13px 16px;border-radius:10px;text-align:center;font-size:15px;font-weight:#{weight};text-decoration:none;" \
      "background:#{band_tok('accent')};color:#{band_tok('on-accent')};"
    style += "border:1px solid #{band_tok('accent')};" if border
    style
  end

  def render_secondary_button(label:, href:)
    table(**TABLE_ATTRS, width: "100%", style: SECONDARY_BUTTON_TABLE_STYLE) do
      tr { td { a(href: href, style: SECONDARY_BUTTON_STYLE, data: { secondary_button: true }) { label } } }
    end
  end

  def render_note = p(style: NOTE_STYLE) { note_text }

  def divider_style = DIVIDER_STYLE

  def render_divider = div(style: divider_style)

  def render_footer
    return div(style: FOOTER_STYLE) { FOOTER_TEXT } unless footer_note

    div(style: FOOTER_STYLE) do
      div(style: FOOTER_NOTE_STYLE, data: { footer_note: true }) { footer_note }
      div(style: FOOTER_ZUBIO_STYLE) { FOOTER_TEXT }
    end
  end
end
