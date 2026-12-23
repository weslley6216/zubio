RSpec::Matchers.define :fit_on_one_line do
  match { |node| node.evaluate_script(<<~JS) == 1 }
    (() => {
      const range = document.createRange();
      range.selectNodeContents(this);
      return new Set([ ...range.getClientRects() ].map((rect) => Math.round(rect.top))).size;
    })()
  JS
end
