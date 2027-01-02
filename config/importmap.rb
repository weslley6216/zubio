# Pin npm packages by running ./bin/importmap

pin "application"
pin "@hotwired/turbo-rails", to: "turbo.min.js"
pin "@hotwired/stimulus", to: "stimulus.min.js"
pin "@hotwired/stimulus-loading", to: "stimulus-loading.js"
pin "@rails/activestorage", to: "activestorage.esm.js"
pin "pwa_install", to: "pwa_install.js"
pin_all_from "app/javascript/controllers", under: "controllers"
pin_all_from "app/javascript/onboarding", under: "onboarding"
pin_all_from "app/javascript/logo", under: "logo"
