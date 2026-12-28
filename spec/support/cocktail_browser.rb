# Register directly with Capybara: the bundled Selenium predates Rails' DriverFinder integration.
Capybara.register_driver :cocktail_browser do |app|
  options = Selenium::WebDriver::Chrome::Options.new
  options.add_argument('--headless=new')
  options.add_argument('--window-size=1280,1000')
  driver_directories = [ENV['CHROMEWEBDRIVER'], *ENV.fetch('PATH').split(File::PATH_SEPARATOR)].compact
  driver_path = ENV['CHROMEDRIVER'] || driver_directories.map { |dir| File.join(dir, 'chromedriver') }.find { |path| File.executable?(path) }
  raise 'Install a matching ChromeDriver on PATH or set CHROMEDRIVER to its executable path (see README).' unless driver_path
  service = Selenium::WebDriver::Chrome::Service.new(path: driver_path)
  Capybara::Selenium::Driver.new(app, browser: :chrome, options: options, service: service)
end
