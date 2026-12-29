require 'rails_helper'

RSpec.describe 'Installable app', type: :system do
  before { driven_by :cocktail_browser }

  let(:browser) { page.driver.browser }

  after do
    browser.delete_network_conditions
    # Going offline logs failed fetches. The browser is shared, so discard them before other specs check its console.
    browser.logs.get(:browser)
  end

  def wait_for_service_worker
    browser.execute_async_script(<<~JS)
      const done = arguments[arguments.length - 1];
      navigator.serviceWorker.ready.then(() => {
        if (navigator.serviceWorker.controller) return done();
        navigator.serviceWorker.addEventListener("controllerchange", () => done(), { once: true });
      });
    JS
  end

  it 'meets the browser install criteria' do
    visit root_path
    wait_for_service_worker
    expect(browser.execute_cdp('Page.getAppManifest')['errors']).to be_empty
    expect(browser.execute_cdp('Page.getInstallabilityErrors')['installabilityErrors']).to be_empty
  end

  it 'shows the offline page for Turbo and full navigations, then recovers, without caching pages' do
    visit root_path
    wait_for_service_worker

    browser.network_conditions = { offline: true, latency: 0, throughput: 0 }
    first('.navbar-toggler').click if page.has_css?('.navbar-toggler', visible: true, wait: 0)
    click_link 'Categories'
    expect(page).to have_css('h1', text: "Can't reach Barkeep")
    expect(page).to have_current_path(reagent_categories_path)

    visit root_path
    expect(page).to have_css('h1', text: "Can't reach Barkeep")

    browser.delete_network_conditions
    visit reagent_categories_path
    expect(page).to have_css('.navbar-brand', text: 'Barkeep')

    cached = browser.execute_async_script(<<~JS)
      const done = arguments[arguments.length - 1];
      (async () => {
        const paths = [];
        for (const name of await caches.keys()) {
          for (const request of await (await caches.open(name)).keys()) paths.push(new URL(request.url).pathname);
        }
        return paths;
      })().then(done);
    JS
    expect(cached).to eq(['/offline.html'])
  end
end
