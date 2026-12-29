class Components::Owner::Onboarding::Split < Components::Base
  ROOT_CLASS = "flex flex-grow flex-col gap-3.5 journey:grid journey:grid-cols-[minmax(0,1fr)_min(620px,43.1vw)] journey:gap-0".freeze
  CONTENT_COLUMN_CLASS = "journey:px-10 journey:py-13 xl:journey:px-20".freeze
  CONTENT_CLASS = "flex flex-col gap-3.5 journey:max-w-[560px] journey:gap-4".freeze
  PREVIEW_COLUMN_CLASS = "journey:border-l journey:border-line journey:bg-(--preview-well) journey:px-6 journey:py-10 xl:journey:px-12".freeze
  DESKTOP_ONLY_CLASS = "hidden journey:block".freeze

  def initialize(preview:, preview_on_phone: false)
    @preview = preview
    @preview_on_phone = preview_on_phone
  end

  def view_template(&content)
    div(class: ROOT_CLASS) do
      div(class: CONTENT_COLUMN_CLASS, data: { content_column: true }) { div(class: CONTENT_CLASS, &content) }
      div(class: preview_column_class, data: { preview_column: true }) { render @preview }
    end
  end

  private

  def preview_column_class
    @preview_on_phone ? PREVIEW_COLUMN_CLASS : "#{DESKTOP_ONLY_CLASS} #{PREVIEW_COLUMN_CLASS}"
  end
end
