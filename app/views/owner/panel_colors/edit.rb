class Views::Owner::PanelColors::Edit < Views::Owner::BrandQuestions::Edit
  PAGE_CLASS = "#{Components::Owner::Panel::CONTENT} grid grid-cols-1 gap-3.5 py-5".freeze
  CARD_CLASS = "rounded-[20px] border border-line bg-surface px-5 py-6".freeze
  FORM_CLASS = "grid grid-cols-1 gap-5".freeze
  SUBMIT_CLASS = "min-h-[52px] w-full cursor-pointer rounded-xl bg-zubio px-4 text-[16px] font-extrabold text-on-zubio".freeze

  private

  def page_class = PAGE_CLASS

  def card_class = CARD_CLASS

  def form_class = FORM_CLASS

  def submit_class = SUBMIT_CLASS
end
