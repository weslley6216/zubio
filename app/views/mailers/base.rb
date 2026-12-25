class Views::Mailers::Base < Views::Base
  FONT_URL = "https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@400;600;700;800&display=swap".freeze
  TABLE_ATTRS = { role: "presentation", cellpadding: 0, cellspacing: 0 }.freeze
  BODY_STYLE = "margin:0;background:#eef2f5;font-family:'Plus Jakarta Sans','Segoe UI',system-ui,sans-serif;-webkit-font-smoothing:antialiased;".freeze
  PREHEADER_STYLE = "display:none;max-height:0;overflow:hidden;".freeze
  OUTER_CELL_STYLE = "padding:20px;".freeze

  def view_template
    doctype
    html(lang: "pt-BR") do
      head do
        meta(charset: "utf-8")
        meta(name: "viewport", content: "width=device-width,initial-scale=1")
        link(rel: "stylesheet", href: FONT_URL)
      end
      body(style: BODY_STYLE) do
        render_preheader
        render_outer_table
      end
    end
  end

  private

  def preheader_text = raise NotImplementedError

  def render_message = raise NotImplementedError

  def render_preheader
    div(style: PREHEADER_STYLE, data: { preheader: true }) { preheader_text }
  end

  def render_outer_table
    table(**TABLE_ATTRS, width: "100%") do
      tr { td(align: "center", style: OUTER_CELL_STYLE) { render_message } }
    end
  end

  def render_definition_rows(pairs, label_style:, value_style:, divider_style:)
    table(**TABLE_ATTRS, width: "100%") do
      pairs.each_with_index do |(caption, text), index|
        tr { td(colspan: 2) { div(style: divider_style) } } if index.positive?
        tr do
          td(style: label_style) { caption }
          td(style: value_style) { text }
        end
      end
    end
  end
end
