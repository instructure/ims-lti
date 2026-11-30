# coding: utf-8
# frozen_string_literal: true

# lib = File.expand_path('../lib', __FILE__)
# $LOAD_PATH.unshift(lib) unless $LOAD_PATH.include?(lib)

require_relative "lib/ims/lti/version"

Gem::Specification.new do |spec|
  spec.name = 'ims-lti'
  spec.version = IMS::LTI::VERSION
  spec.authors = ['Instructure']
  spec.email = 'opensource@instructure.com'
  spec.summary = %q{Ruby library for creating IMS LTI tool providers and consumers}
  spec.homepage = %q{http://github.com/instructure/ims-lti}
  spec.license = 'MIT'

  spec.files = Dir['{lib}/**/*'] + ['LICENSE.txt', 'README.md', 'Changelog.txt']

  spec.metadata["rubygems_mfa_required"] = "true"

  spec.required_ruby_version = ">= 3.2"

  spec.add_dependency 'addressable', '~> 2.5', '>= 2.5.1'
  spec.add_dependency 'builder', '~> 3.2'
  spec.add_dependency 'faraday', '< 3.0'
  spec.add_dependency 'json-jwt', '~> 1.17'
  spec.add_dependency 'simple_oauth', '>= 0.3.1', '< 2.0'
  spec.add_dependency 'rexml'

  spec.add_development_dependency 'rake', '~> 13.0'
  spec.add_development_dependency 'rspec', '~> 3.2'
  spec.add_development_dependency 'timecop', '~>0.8'
end
