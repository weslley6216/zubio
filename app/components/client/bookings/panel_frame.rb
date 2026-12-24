class Components::Client::Bookings::PanelFrame < Components::Base
  include Phlex::Rails::Helpers::TurboFrameTag

  FRAME_ID = "booking".freeze
  FRAME_CLASS = "lg:flex lg:flex-col lg:h-full".freeze
  CONTENT_CLASS = "relative lg:flex lg:flex-col lg:h-full".freeze
  SKELETON_CLASS = "absolute inset-0 grid grid-rows-[repeat(auto-fill,46px)] auto-rows-[0px] gap-2 overflow-hidden".freeze
  SKELETON_ROW_CLASS = "rounded-[10px] bg-line-strong motion-safe:animate-pulse".freeze
  SKELETON_ROWS = 6

  def initialize(panel: nil)
    @panel = panel
  end

  def view_template
    turbo_frame_tag(FRAME_ID, class: FRAME_CLASS, data: { booking_desktop_target: "frame" }) do
      div(class: CONTENT_CLASS) do
        div(class: FRAME_CLASS, data: { frame_content: true }) { render @panel if @panel }
        render_skeleton
      end
    end
  end

  private

  def render_skeleton
    div(aria_hidden: "true", data: { skeleton: true }, class: SKELETON_CLASS) do
      SKELETON_ROWS.times { div(class: SKELETON_ROW_CLASS) }
    end
  end
end
