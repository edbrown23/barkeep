# Ruby2Shell remediation

## Problem

The repository pinned Ruby 3.2.2 in `.ruby-version`, `Gemfile`, `Gemfile.lock`,
and `Dockerfile`. Ruby2Shell (CVE-2026-132825 / GHSA-34m4-m9fh-gqp5) affects
this runtime, including default Rails deployments. Ruby 3.2 is end of life and
does not receive this fix.

## Implementation

- Updated the development, Bundler, and Docker runtime pins to Ruby 3.3.14.
- Replaced the direct Hpricot dependency with the already locked Nokogiri
  dependency.
- Updated the importer to use `Nokogiri::HTML4` and arrays for filtering
  searched nodes.
- Added parser regression specs for recipe-link filtering and ingredient
  parsing.
- Documented the required rebuild, redeploy, and runtime verification steps.

## Validation

- `ruby -c Gemfile` passed.
- `ruby -c lib/tasks/source_things.rake` passed.
- `git diff --check` passed.
- Ruby 3.3.14 is not installed in this environment, so Bundler and the RSpec
  regression spec could not run against the patched runtime.
- Ruby 3.2.2 can load Rails 8.1.3.1 and Nokogiri 1.19.4, but the available
  Bundler/RubyGems combination cannot run the application test suite outside
  the locked Ruby runtime.

## Rollout

Install Ruby 3.3.14, run `bundle install`, execute the regression and
application checks, then rebuild and redeploy the application image. Restart
all Ruby processes and confirm `ruby -v` reports 3.3.14 inside the running
container. Any `RUBY_VERSION` build override must also use a patched release.
