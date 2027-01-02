class Components::Owner::BrandQuestion::Logo < Components::Base
  include Components::Form::Styles

  HEADING_ID = "form-heading".freeze
  TITLE = "Tem uma logo?".freeze
  SUBTITLE = "Pode ser a foto que você usa no Instagram.".freeze
  FULL_TITLE = "Ficou boa?".freeze
  FULL_SUBTITLE = "É assim que ela aparece na sua página e no app.".freeze
  GALLERY_LABEL = "Galeria".freeze
  CAMERA_LABEL = "Câmera".freeze
  CHANGE_LABEL = "Trocar imagem".freeze
  ADJUST_LABEL = "Ajustar".freeze
  PAGE_CARD_LABEL = "Na sua página".freeze
  REMOVE_LABEL = "Remover a logo".freeze
  UPLOAD_TITLE = "Escolher da galeria".freeze
  UPLOAD_SUBTITLE = "Ou tire uma foto agora.".freeze
  NO_LOGO_LABEL = "Sem logo por enquanto".freeze
  NO_LOGO_TEXT = "Usamos a inicial do seu nome em um quadrinho com a sua cor. Dá para trocar depois.".freeze
  MEGABYTE = 1.megabyte
  PREVIEW_ALT = "Prévia da logo escolhida".freeze
  DROPZONE_TITLE = "Arraste a imagem para cá".freeze
  DROPZONE_OR = "ou".freeze
  DROPZONE_CHOOSE_LABEL = "Escolher do computador".freeze
  DROPZONE_AGAIN_NOTE = "Ou arraste outra para cá.".freeze
  DROPZONE_ACTIONS = "dragover->logo#dragover drop->logo#drop".freeze
  OUTSIDE_ACTION = "dragover@window->logo#refuseOutside".freeze
  MOBILE_ONLY_CLASS = "journey:hidden".freeze
  DESKTOP_ONLY_CLASS = "hidden journey:inline".freeze

  TITLE_CLASS = "text-[26px] leading-[1.2] font-extrabold tracking-tight text-balance text-ink journey:text-[36px] journey:tracking-[-0.025em]".freeze
  SUBTITLE_CLASS = "mt-4 text-sm leading-[1.5] text-ink-muted".freeze
  PREVIEW_CLASS = "mt-4 grid justify-items-center gap-2 rounded-xl border border-dashed border-line-strong bg-surface-2 p-6".freeze
  HINT_CLASS = "text-center text-xs leading-snug text-ink-muted".freeze
  ACTIONS_CLASS = "mt-3 grid grid-cols-2 gap-2".freeze
  PICKER_CLASS = "inline-flex h-11 w-full cursor-pointer items-center justify-center rounded-lg border border-line-strong text-sm font-bold text-ink focus-within:outline-2 focus-within:outline-offset-2 focus-within:outline-(--theme-accent-vivid)".freeze
  REMOVE_CLASS = "mt-3 flex items-center gap-2 text-sm text-ink-muted".freeze

  EMPTY_UPLOAD_CLASS = "mt-4 flex flex-col items-center gap-3 rounded-2xl border-2 border-dashed border-line-strong bg-surface px-5 py-7 " \
    "group-has-[[data-logo-target=preview]:not([hidden])]:hidden".freeze
  UPLOAD_ICON_WRAPPER_CLASS = "grid h-14 w-14 place-items-center rounded-full bg-[#E6E1FD]".freeze
  UPLOAD_ICON_CLASS = "h-6.5 w-6.5 text-[#4830C4]".freeze
  UPLOAD_TITLE_CLASS = "text-base font-extrabold text-ink".freeze
  UPLOAD_SUBTITLE_CLASS = "text-center text-[13px] leading-normal text-ink-muted".freeze
  ONBOARDING_ACTIONS_CLASS = "mt-0.5 flex gap-2".freeze
  PRIMARY_PICKER_CLASS = "inline-flex h-11 cursor-pointer items-center justify-center rounded-[10px] bg-zubio px-4 text-sm font-bold text-on-zubio focus-within:outline-2 focus-within:outline-offset-2 focus-within:outline-zubio".freeze
  SECONDARY_PICKER_CLASS = "inline-flex h-11 cursor-pointer items-center justify-center rounded-[10px] border border-line-strong px-4 text-sm font-bold text-ink focus-within:outline-2 focus-within:outline-offset-2 focus-within:outline-zubio".freeze
  FULL_UPLOAD_CLASS = "mt-3.5 hidden flex-col items-center gap-[18px] rounded-2xl border border-line bg-surface px-5 py-[34px] journey:mt-4 journey:flex-row journey:gap-7 journey:p-7 " \
    "group-has-[[data-logo-target=preview]:not([hidden])]:flex".freeze
  CHANGE_PICKER_CLASS = "inline-flex min-h-11 cursor-pointer items-center justify-center rounded-xl border-[1.5px] border-line-strong bg-transparent px-4 text-[14px] font-extrabold text-ink journey:min-h-11.5 journey:text-[15px] journey:leading-[normal] focus-within:outline-2 focus-within:outline-offset-2 focus-within:outline-zubio".freeze
  FULL_UPLOAD_ACTIONS_CLASS = "contents journey:flex journey:flex-col journey:items-start journey:gap-3".freeze
  DROPZONE_NOTE_CLASS = "hidden text-[14px] leading-[normal] text-ink-muted journey:block".freeze
  PAGE_CARD_CLASS = "mt-3.5 hidden gap-3 rounded-2xl border border-line bg-surface p-4 group-has-[[data-logo-target=preview]:not([hidden])]:grid journey:hidden!".freeze
  PAGE_CARD_LABEL_CLASS = "#{SECTION_LABEL} leading-[normal] text-ink-subtle".freeze
  PAGE_CARD_ROW_CLASS = "flex items-center gap-3".freeze
  PAGE_CARD_LOGO_CLASS = "h-11 w-11 flex-none rounded-[10px] object-cover".freeze
  PAGE_CARD_TEXT_CLASS = "grid min-w-0 gap-0.5".freeze
  PAGE_CARD_NAME_CLASS = "truncate text-[15px] leading-[normal] font-extrabold text-ink".freeze
  PAGE_CARD_HOST_CLASS = "truncate text-[12px] leading-[normal] text-ink-muted".freeze
  NO_LOGO_CARD_CLASS = "mt-4 grid gap-3 rounded-2xl border border-line bg-surface p-4".freeze
  NO_LOGO_LABEL_CLASS = "#{SECTION_LABEL} text-ink-subtle".freeze
  NO_LOGO_ROW_CLASS = "flex items-center gap-3".freeze
  NO_LOGO_TEXT_CLASS = "text-[13px] leading-normal text-ink-muted".freeze

  STATE_CLASS = "mt-2 text-center text-xs leading-snug text-ink-muted".freeze
  ONBOARDING_STATE_CLASS = "mt-2 text-center text-xs leading-snug text-ink-muted group-data-[upload-state=done]:sr-only".freeze
  ONBOARDING_SUBTITLE_CLASS = "mt-4 text-sm leading-[1.5] text-ink-muted group-has-[[data-logo-target=preview]:not([hidden])]:mt-2 journey:mt-4! journey:text-[16px] journey:leading-[1.5]".freeze
  ONBOARDING_PREVIEW_CLASS = "h-[132px] w-[132px] flex-none rounded-[30px] object-cover journey:h-42 journey:w-42 journey:rounded-[39px]".freeze
  SETTINGS_PREVIEW_CLASS = "h-12 w-12 rounded-xl object-cover".freeze
  HEADING_VISIBILITY_CLASS = "group-has-[[data-logo-target=preview]:not([hidden])]:hidden".freeze
  FULL_HEADING_VISIBILITY_CLASS = "hidden group-has-[[data-logo-target=preview]:not([hidden])]:inline".freeze

  ADJUST_ROW_CLASS = "flex gap-2.5".freeze
  ADJUST_BUTTON_CLASS = "inline-flex min-h-11 cursor-pointer items-center justify-center gap-2 rounded-xl border-[1.5px] border-line-strong bg-transparent px-4 text-[14px] font-extrabold text-ink journey:min-h-11.5 journey:text-[15px] journey:leading-[normal] focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-zubio".freeze
  ADJUST_ICON_CLASS = "h-4 w-4".freeze
  FILLED_PREVIEW_CLASS = "h-[132px] w-[132px] rounded-[31px] object-cover shadow-[0_0_0_1px_#e4eaef]".freeze

  def initialize(tenant:, branding:, direct_upload_url: nil, onboarding: false)
    @tenant = tenant
    @branding = branding
    @direct_upload_url = direct_upload_url
    @onboarding = onboarding
  end

  def view_template
    div(data: root_data, class: (@onboarding ? "group" : nil)) do
      render_heading
      input(type: "hidden", name: "branding[logo]", value: signed_id_value, data: { "logo-target": "signedId" }) if direct_upload?
      if @onboarding
        render_upload_area
        render_no_logo_card unless attached?
      else
        render_preview
        render_actions
        render_remove if attached?
      end
      render_source_and_frame_fields
      render Components::Owner::BrandQuestion::LogoCropper.new(hint: cropper_hint)
    end
  end

  private

  def render_heading
    return render_static_heading unless @onboarding

    h1(id: HEADING_ID, class: TITLE_CLASS) do
      span(class: HEADING_VISIBILITY_CLASS) { TITLE }
      span(class: FULL_HEADING_VISIBILITY_CLASS) { FULL_TITLE }
    end
    p(class: ONBOARDING_SUBTITLE_CLASS) do
      span(class: HEADING_VISIBILITY_CLASS) { SUBTITLE }
      span(class: FULL_HEADING_VISIBILITY_CLASS) { FULL_SUBTITLE }
    end
  end

  def render_static_heading
    h1(id: HEADING_ID, class: TITLE_CLASS) { TITLE }
    p(class: SUBTITLE_CLASS) { SUBTITLE }
  end

  def direct_upload? = @direct_upload_url.present?

  def root_data
    data = {
      controller: "logo",
      logo_max_bytes_value: Branding::LOGO_MAX_BYTES,
      logo_content_types_value: Branding::LOGO_CONTENT_TYPES.to_json
    }
    data[:action] = OUTSIDE_ACTION if @onboarding
    data[:logo_url_value] = @direct_upload_url if direct_upload?
    data[:logo_blob_path_value] = rails_service_blob_proxy_path("SIGNEDID", "FILENAME", only_path: true) if @onboarding && direct_upload?
    data[:logo_source_blob_path_value] = rails_service_blob_proxy_path("SIGNEDID", "FILENAME", only_path: true) if @onboarding && direct_upload?
    data[:logo_existing_source_url_value] = rails_storage_proxy_path(@branding.logo_source) if @branding.logo_source.attached?
    data
  end

  def render_source_and_frame_fields
    if direct_upload?
      input(type: "hidden", name: "branding[logo_source]", value: source_signed_id_value, data: { "logo-target": "sourceSignedId" })
    else
      input(type: "file", name: "branding[logo_source]", accept: accept, hidden: true, data: { "logo-target": "sourceFile" })
    end
    input(type: "hidden", name: "branding[logo_frame]", value: @branding.logo_frame.to_json, data: { "logo-target": "frame" })
  end

  def render_preview
    div(class: PREVIEW_CLASS) do
      div(data: { "logo-target": "placeholder" }) do
        render Components::Owner::Emblem.new(tenant: @tenant, branding: @branding, size: :large)
      end
      img(src: "", alt: PREVIEW_ALT, hidden: true, class: attached? ? FILLED_PREVIEW_CLASS : SETTINGS_PREVIEW_CLASS, data: { "logo-target": "preview" })
      span(class: HINT_CLASS) { hint } unless attached?
    end
    p(class: STATE_CLASS, aria_live: "polite", data: { "logo-target": "state" })
  end

  def render_actions
    if attached?
      render_adjust_and_change_row
    else
      div(class: ACTIONS_CLASS) do
        render_picker(GALLERY_LABEL, PICKER_CLASS, {})
        render_picker(CAMERA_LABEL, PICKER_CLASS, { capture: "environment" })
      end
    end
    render Components::Form::Errors.new(messages: @branding.errors[:logo])
  end

  def render_adjust_and_change_row
    div(class: ADJUST_ROW_CLASS) do
      render_adjust_button
      render_picker(CHANGE_LABEL, CHANGE_PICKER_CLASS, {})
    end
  end

  def render_adjust_button
    button(type: "button", class: ADJUST_BUTTON_CLASS, data: { action: "logo#edit" }) do
      render Components::Icon.new(:frame, stroke_width: "2.2", class: ADJUST_ICON_CLASS)
      plain ADJUST_LABEL
    end
  end

  def render_upload_area
    render_empty_upload_state
    render_full_upload_state
    render_page_card
    p(class: ONBOARDING_STATE_CLASS, aria_live: "polite", data: { "logo-target": "state" })
    render Components::Form::Errors.new(messages: @branding.errors[:logo])
  end

  def render_empty_upload_state
    div(class: EMPTY_UPLOAD_CLASS, data: { action: DROPZONE_ACTIONS }) do
      div(class: UPLOAD_ICON_WRAPPER_CLASS, hidden: attached?, data: { "logo-target": "placeholder" }) { render_upload_icon }
      p(class: UPLOAD_TITLE_CLASS) do
        span(class: MOBILE_ONLY_CLASS) { UPLOAD_TITLE }
        span(class: DESKTOP_ONLY_CLASS) { DROPZONE_TITLE }
      end
      p(class: UPLOAD_SUBTITLE_CLASS) do
        span(class: MOBILE_ONLY_CLASS) { UPLOAD_SUBTITLE }
        span(class: DESKTOP_ONLY_CLASS) { DROPZONE_OR }
      end
      div(class: ONBOARDING_ACTIONS_CLASS) do
        render_picker(GALLERY_LABEL, PRIMARY_PICKER_CLASS, {}, desktop_text: DROPZONE_CHOOSE_LABEL)
        render_picker(CAMERA_LABEL, "#{SECONDARY_PICKER_CLASS} journey:hidden", { capture: "environment" })
      end
      p(class: HINT_CLASS) { hint }
    end
  end

  def render_full_upload_state
    div(class: FULL_UPLOAD_CLASS, data: { action: DROPZONE_ACTIONS }) do
      img(src: preview_src, alt: PREVIEW_ALT, hidden: !attached?, class: ONBOARDING_PREVIEW_CLASS, data: { "logo-target": "preview" })
      div(class: FULL_UPLOAD_ACTIONS_CLASS) do
        render_adjust_and_change_row
        p(class: DROPZONE_NOTE_CLASS) { DROPZONE_AGAIN_NOTE }
      end
    end
  end

  def render_page_card
    div(class: PAGE_CARD_CLASS, data: { logo_card: true }) do
      span(class: PAGE_CARD_LABEL_CLASS) { PAGE_CARD_LABEL }
      div(class: PAGE_CARD_ROW_CLASS) do
        img(src: preview_src, alt: "", class: PAGE_CARD_LOGO_CLASS)
        div(class: PAGE_CARD_TEXT_CLASS) do
          span(class: PAGE_CARD_NAME_CLASS, data: { "brand-address-target": "namePreview" }) { @tenant.name }
          span(class: PAGE_CARD_HOST_CLASS, data: { "brand-address-target": "address" }) { Tenant::PLATFORM_HOST }
        end
      end
    end
  end

  def render_upload_icon
    render Components::Icon.new(:share, class: UPLOAD_ICON_CLASS)
  end

  def render_no_logo_card
    div(class: NO_LOGO_CARD_CLASS, data: { "logo-target": "noLogo" }) do
      span(class: NO_LOGO_LABEL_CLASS) { NO_LOGO_LABEL }
      div(class: NO_LOGO_ROW_CLASS) do
        render Components::Owner::Emblem.new(tenant: @tenant, branding: @branding, size: :large, tone: :platform)
        p(class: NO_LOGO_TEXT_CLASS) { NO_LOGO_TEXT }
      end
    end
  end

  def render_picker(text, picker_class, extra, desktop_text: nil)
    label(class: picker_class) do
      if desktop_text
        span(class: MOBILE_ONLY_CLASS) { text }
        span(class: DESKTOP_ONLY_CLASS) { desktop_text }
      else
        plain text
      end
      input(type: "file", name: field_name, accept: accept, class: "sr-only",
        data: { action: picker_actions }, **extra)
    end
  end

  def field_name = direct_upload? ? nil : "branding[logo]"

  def picker_actions = "logo#choose"

  def render_remove
    label(class: REMOVE_CLASS) do
      input(type: "hidden", name: "branding[remove_logo]", value: "0")
      input(type: "checkbox", name: "branding[remove_logo]", value: "1", class: CHECKBOX)
      plain REMOVE_LABEL
    end
  end

  def attached? = @branding.logo_stored?

  def signed_id_value = attached? ? @branding.logo.blob.signed_id : nil

  def source_signed_id_value = @branding.logo_source.attached? ? @branding.logo_source.blob.signed_id : nil

  def cropper_hint = "Logo de #{@tenant.name}"

  def preview_src = attached? ? rails_storage_proxy_path(@branding.logo) : ""

  def accept = Branding::LOGO_CONTENT_TYPES.join(",")

  def hint = "PNG, JPG ou WEBP, até #{Branding::LOGO_MAX_BYTES / MEGABYTE} MB."
end
