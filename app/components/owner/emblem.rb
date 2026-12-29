class Components::Owner::Emblem < Components::Base
  SIZES = {
    small: "h-7 w-7 rounded-lg text-xs",
    medium: "h-8 w-8 rounded-lg",
    header: "h-9 w-9 rounded-[10px] text-[15px]",
    band: "h-[38px] w-[38px] rounded-[9px] text-[17px]",
    large: "h-12 w-12 rounded-[14px] text-[21px]",
    address: "h-11 w-11 rounded-[13px] text-[19px]",
    preview: "h-11 w-11 rounded-[10px] text-[20px] journey:h-14 journey:w-14 journey:rounded-[13px] journey:text-[26px]",
    row: "h-7.5 w-7.5 rounded-[7px] text-sm journey:h-8.5 journey:w-8.5 journey:rounded-lg journey:text-[16px] journey:leading-[normal]",
    showcase: "h-13 w-13 rounded-[14px] text-[24px] leading-[normal] lg:h-14 lg:w-14 lg:rounded-[13px] lg:text-[26px]",
    login: "h-16 w-16 rounded-[18px] text-[28px] leading-[normal]",
    client: "h-10 w-10 rounded-[11px] text-[18px]"
  }.freeze
  TONES = {
    platform: "bg-zubio text-on-zubio",
    accent: "bg-(--theme-accent-vivid) text-(--theme-on-accent-vivid)",
    card: "bg-(--theme-card) text-(--theme-on-card)",
    panel: "bg-(--panel-emblem) text-(--on-panel-emblem)"
  }.freeze
  IMAGE_CLASS = "flex-none object-cover".freeze
  INITIAL_CLASS = "grid flex-none place-items-center font-extrabold".freeze

  def initialize(tenant:, branding:, size:, tone: :accent)
    @tenant = tenant
    @branding = branding
    @size = size
    @tone = tone
  end

  def view_template
    size_class = SIZES.fetch(@size)
    logo = @branding.header_logo

    if logo
      img(src: rails_storage_proxy_path(logo), alt: "", class: "#{size_class} #{IMAGE_CLASS}", data: { brand_logo: true })
    else
      span(class: "#{size_class} #{INITIAL_CLASS} #{TONES.fetch(@tone)}", data: { brand_initial: true }) { @tenant.initial }
    end
  end
end
