# frozen_string_literal: true

require "uri"

module IMS::LTI::Models
  class LTIModel
    LTI_VERSION_2P0 = "LTI-2p0"
    LTI_VERSION_2P1 = "LTI-2p1"

    class << self
      attr_writer :attributes

      def attributes
        if self == LTIModel
          @attributes || []
        else
          superclass.send(:attributes) | (@attributes || [])
        end
      end

      def add_attributes(attribute, *attrs)
        attrs.unshift(attribute)
        attrs -= attributes
        return unless attrs.size.positive?

        self.attributes += attrs
        attr_accessor(attrs.shift, *attrs)
      end

      def add_attribute(attribute, options = {})
        @serialization_options ||= {}
        keys = @serialization_options.keys + options.keys
        keys.each do |k|
          @serialization_options[k] ||= {}
          if options.key?(k)
            @serialization_options[k][attribute] =
              options[k]
          else
            @serialization_options[k].delete(attribute)
          end
        end
        return if attributes.include? attribute

        self.attributes += [attribute]
        attr_accessor(attribute)
      end

      def inherit_attributes(attrs)
        self.attributes += attrs
      end

      def inherited(subclass)
        subclass.inherit_attributes(attributes)
        super
      end

      def from_json(json)
        new.from_json(json)
      end

      def serialization_options
        @serialization_options ||= {}
        if name == "IMS::LTI::Models::LTIModel"
          @serialization_options
        else
          opts = superclass.send(:serialization_options) || {}
          keys = opts.keys | @serialization_options.keys
          keys.to_h { |k| [k, (opts[k] || {}).merge(@serialization_options[k] || {})] }
        end
      end
    end

    def initialize(attributes = {})
      @ext_attributes = {}
      @unknown_attributes = {}
      self.attributes = attributes
    end

    def attributes
      attrs = {}
      self.class.attributes.each do |a|
        value = instance_variable_get("@#{a}")
        attrs[a.to_s] = value unless value.nil?
      end
      attrs
    end

    def attributes=(attrs)
      attrs.each do |k, v|
        if self.class.attributes.include?(k.to_sym)
          send(:"#{k}=", v)
        elsif /^ext_/.match?(k.to_s)
          @ext_attributes[k.to_sym] = v
        else
          warn("Unknown attribute '#{k}'")
          @unknown_attributes[k.to_sym] = v
        end
      end
    end

    def as_json(**)
      json_hash = attributes
      serialization_attrs_for(:json_key).each { |attr| json_hash.delete(attr.to_s) }
      serialization_attrs_for(:relation).each do |attr|
        val = attributes[attr.to_s]
        if val.is_a?(Array)
          json_hash[json_key(attr)] = val.map(&:as_json)
        elsif val
          json_hash[json_key(attr)] = val.as_json
        end
      end
      json_hash = @unknown_attributes.merge(json_hash)
      json_hash = @ext_attributes.merge(json_hash)
      json_hash.merge! to_json_conversions
      json_hash.merge! to_json_keys
      json_hash
    end

    def to_json(*_args)
      as_json.to_json
    end

    def from_json(json)
      json = json.to_json unless json.is_a?(String)
      begin
        data = JSON.parse(json)
      rescue
        data = JSON.parse(URI::DEFAULT_PARSER.unescape(json))
      end

      if data.is_a? Array
        data.map { |hash| self.class.from_json(hash.to_json) }
      else
        process_json_hash(data)
      end
    end

    def method_missing(meth, *args, &)
      name = meth.to_s
      hash = name.start_with?("ext_") ? @ext_attributes : @unknown_attributes
      if name.end_with?("=")
        hash[name.delete_suffix("=").to_sym] = args[0]
      else
        hash[meth]
      end
    end

    def respond_to_missing?(meth, include_private = false)
      name = meth.to_s
      name.start_with?("ext_") || name.end_with?("=") || @unknown_attributes&.key?(meth) || super
    end

    private

    def process_json_hash(hash)
      change_json_keys_to_attrs!(hash)
      hash.merge! from_json_conversions(hash)
      deserialize_json_relations!(hash)
      self.attributes = (hash)
      self
    end

    def serialization_attrs_for(*keys)
      Array.new(serialization_options.keys & keys).map { |opt| serialization_options[opt].keys }.flatten.uniq
    end

    def to_json_conversions
      result = {}
      if (converters = serialization_options[:json_converter])
        converters.each do |attr, converter|
          value = attributes[attr.to_s]
          result[json_key(attr)] = get_constant(converter).to_json_value(value) if value
        end
      end
      result
    end

    def to_json_keys
      result = {}
      if (attrs = serialization_attrs_for(:json_key))
        conversion_attrs = serialization_attrs_for(:json_converter)
        relation_attrs = serialization_attrs_for(:relation)
        attrs.each do |attr|
          unless (conversion_attrs | relation_attrs).include?(attr) || attributes[attr.to_s].nil?
            result[json_key(attr)] =
              attributes[attr.to_s]
          end
        end
      end
      result
    end

    def change_json_keys_to_attrs!(json_hash)
      return unless (attrs = serialization_attrs_for(:json_key))

      attrs.each do |attr|
        key = json_key(attr)
        json_hash[attr.to_s] = json_hash.delete(key) if json_hash.key?(key)
      end
    end

    def from_json_conversions(hash)
      result = {}
      if (converters = serialization_options[:json_converter])
        converters.each do |attr, converter|
          result[attr] = get_constant(converter).from_json_value(hash[attr.to_s]) if hash[attr.to_s]
        end
      end
      result
    end

    def deserialize_json_relations!(hash)
      return unless (relations = serialization_options[:relation])

      attrs = {}
      relations.each do |attr, relation|
        hash_val = hash.delete(attr.to_s)
        attrs[attr.to_s] = get_constant(relation).new.from_json(hash_val.to_json) if hash_val
      end
      self.attributes = attrs
    end

    def json_key(attr)
      if (json_keys = serialization_options[:json_key])
        json_keys[attr] || attr
      else
        attr
      end.to_s
    end

    def serialization_options
      self.class.serialization_options
    end

    def get_constant(constant)
      obj = Object
      constant.split("::").each { |c| obj = obj.const_get(c) }
      obj
    end
  end
end
