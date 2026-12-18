# Capybara 3.40 resets Chrome between tests with
# Storage.clearDataForOrigin(origin: '*'), and Chrome 159+ rejects '*' as
# "not a valid URL". Clear all cookies and the app server's origin instead.
# Remove once Capybara ships a fix.
module ChromeStorageResetWithoutWildcard
  def execute_cdp(cmd, params = {})
    return super unless cmd == 'Storage.clearDataForOrigin' && params[:origin] == '*'

    super('Network.clearBrowserCookies')
    origin = Capybara.current_session.server&.base_url
    super(cmd, params.merge(origin: origin)) if origin
  end
end

Capybara::Selenium::Driver::ChromeDriver.prepend(ChromeStorageResetWithoutWildcard)
