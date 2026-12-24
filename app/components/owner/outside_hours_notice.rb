class Components::Owner::OutsideHoursNotice < Components::Base
  HEADING_SINGULAR = "1 agendamento ficou fora".freeze
  REASSURANCE_SINGULAR = "Ele continua valendo — fale com o cliente se precisar remarcar.".freeze
  REASSURANCE_PLURAL = "Eles continuam valendo — fale com os clientes se precisar remarcar.".freeze

  FRAME_CLASS = "flex items-start gap-2.5 rounded-[10px] border border-danger-line bg-danger-soft px-3.5 py-3 lg:gap-3 lg:rounded-[12px] lg:px-4 lg:py-3.5".freeze
  ICON_CLASS = "mt-px h-[18px] w-[18px] flex-none text-danger lg:mt-0".freeze
  BODY_CLASS = "flex flex-col gap-0.5".freeze
  HEADING_CLASS = "text-[13px] leading-[normal] font-bold text-danger lg:text-[14px]".freeze
  LINE_CLASS = "text-[12px] leading-[1.5] text-danger-soft-ink lg:text-[13px]".freeze

  def initialize(conflicts:)
    @conflicts = conflicts
  end

  def view_template
    return if @conflicts.empty?

    div(class: FRAME_CLASS, data: { outside_hours: true }) do
      render Components::Icon.new(:circle_alert, class: ICON_CLASS)
      div(class: BODY_CLASS) do
        span(class: HEADING_CLASS, data: { outside_hours_heading: true }) { heading }
        span(class: LINE_CLASS, data: { outside_hours_body: true }) { body }
      end
    end
  end

  private

  def heading
    @conflicts.one? ? HEADING_SINGULAR : "#{@conflicts.size} agendamentos ficaram fora"
  end

  def body
    "#{@conflicts.map { |appointment| line_for(appointment) }.join('; ')}. #{reassurance}"
  end

  def reassurance
    @conflicts.one? ? REASSURANCE_SINGULAR : REASSURANCE_PLURAL
  end

  def line_for(appointment)
    "#{appointment.client.name}, #{appointment.starts_at.strftime('%d/%m')} às #{appointment.starts_at.strftime('%H:%M')}"
  end
end
