module Components::Owner::AuthStyles
  CARD_CLASS = "flex flex-col gap-[14px] rounded-2xl border border-line bg-surface p-5".freeze
  FIELD_CLASS = "flex flex-col gap-1.5".freeze
  LABEL_CLASS = "text-[11px] leading-[normal] font-bold uppercase tracking-[0.06em] text-ink-muted".freeze
  EMAIL_CONTROL_BASE = "w-full rounded-[10px] bg-surface px-3.5 text-base leading-[normal] font-bold tabular-nums text-ink".freeze
  EMAIL_CONTROL_CLASS = "#{EMAIL_CONTROL_BASE} min-h-[50px] border border-line-strong aria-invalid:border-2 aria-invalid:border-danger".freeze
  BRAND_EMAIL_CONTROL_CLASS = "#{EMAIL_CONTROL_BASE} min-h-[52px] border-2 border-(--theme-accent)".freeze
  SUBMIT_CLASS = "flex min-h-[50px] w-full items-center justify-center gap-2 rounded-xl bg-(--theme-accent) text-[15px] leading-[normal] font-extrabold text-(--theme-on-accent)".freeze
  BOX_CLASS = "flex flex-col gap-0.5 rounded-xl border border-line bg-surface px-4 py-3.5".freeze
  BOX_LABEL_CLASS = "text-[12px] leading-[normal] text-ink-muted".freeze
  BOX_EMAIL_CLASS = "wrap-anywhere text-[14px] leading-[normal] font-bold text-ink".freeze
  HINT_CLASS = "text-center text-[13px] leading-[1.55] text-ink-muted".freeze
end
