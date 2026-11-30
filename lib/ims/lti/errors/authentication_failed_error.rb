# frozen_string_literal: true

module IMS::LTI::Errors
  class AuthenticationFailedError < StandardError
    attr_reader :response

    def initialize(response: nil)
      super()
      @response = response
    end
  end
end
