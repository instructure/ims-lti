# frozen_string_literal: true

module IMS::LTI
  module Errors
    require_relative "errors/invalid_lti_config_error"
    require_relative "errors/tool_proxy_registration_error"
    require_relative "errors/invalid_tool_consumer_profile"
    require_relative "errors/authentication_failed_error"
  end
end
