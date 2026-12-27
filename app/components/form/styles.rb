module Components::Form::Styles
  LABEL = "block text-sm font-medium text-ink".freeze
  CONTROL = "mt-1 h-11 w-full rounded-md border border-line bg-surface px-3 text-ink aria-invalid:border-2 aria-invalid:border-danger".freeze
  TEXTAREA = "mt-1 w-full rounded-md border border-line bg-surface px-3 py-2 text-ink aria-invalid:border-2 aria-invalid:border-danger".freeze
  HINT = "mt-1 text-xs leading-snug text-ink-muted".freeze
  CHECKBOX = "rounded border-line".freeze
  SUBMIT = "h-12 w-full cursor-pointer rounded-md bg-(--theme-accent) px-4 font-extrabold text-(--theme-on-accent)".freeze
  PLATFORM_SUBMIT = "h-12 w-full cursor-pointer rounded-md bg-zubio px-4 font-extrabold text-on-zubio".freeze
  SECTION_LABEL = "text-[11px] font-bold uppercase tracking-[0.08em]".freeze
  SWATCH_CLASS = "block h-11 w-11 rounded-xl shadow-[inset_0_0_0_1px_rgba(14,26,36,0.12)] peer-checked:shadow-[0_0_0_2px_#ffffff,0_0_0_4px_#0e1a24]".freeze
end
