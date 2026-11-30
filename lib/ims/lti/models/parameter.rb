# frozen_string_literal: true

module IMS::LTI::Models
  class Parameter < LTIModel
    add_attributes :name, :variable, :fixed

    def fixed?
      !fixed.nil? && fixed.to_s.strip != ""
    end

    def self.process_params(parameters, lookup_hash)
      [*parameters].each_with_object({}) do |param, hash|
        hash[param.name] =
          param.fixed? ? param.fixed : expand_variable(lookup_hash[param.variable]) || ("$" + param.variable)
      end
    end

    def ==(other)
      fixed? == other.fixed? && name == other.name && fixed == other.fixed
    end

    def self.expand_variable(value)
      value.respond_to?(:call) ? value.call : value
    end
  end
end
