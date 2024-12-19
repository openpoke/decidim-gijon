# frozen_string_literal: true

$LOAD_PATH.push File.expand_path("lib", __dir__)

Gem::Specification.new do |s|
  s.name = "decidim-group_registrations"
  s.summary = "Allows groups to be registered directly when registering an user"
  s.description = s.summary
  s.required_ruby_version = ">= 3.1"
  s.version = "0.1"
  s.authors = ["Ivan Vergés"]
  s.email = ["ivan@pokecode.net"]

  s.files = Dir["{app,config,lib}/**/*", "Rakefile", "README.md"]

  s.add_dependency "decidim-admin", "~> 0.28.0"
  s.add_dependency "decidim-core", "~> 0.28.0"
  s.add_dependency "deface", "~> 1.9"

  s.add_development_dependency "decidim-dev", "~> 0.28.0"
  s.metadata["rubygems_mfa_required"] = "true"
end
