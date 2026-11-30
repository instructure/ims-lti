# frozen_string_literal: true

require "spec_helper"

module IMS::LTI::Models
  describe LTIModel do
    let(:class_a) do
      Class.new(described_class) do
        add_attribute :aisle
      end
    end

    it "can initilize with a hash" do
      subclass = Class.new(described_class)
      subclass.add_attributes(:one, :two)
      obj = subclass.new(one: 1, two: 2)
      expect(obj.one).to eq 1
      expect(obj.two).to eq 2
    end

    it "when initialized with unsupported attributes" do
      obj = described_class.new(one: 1, two: 2, three: 3)
      expect(obj.instance_variable_get(:@one)).to be_nil
      expect(obj.instance_variable_get(:@two)).to be_nil
      expect(obj.instance_variable_get(:@three)).to be_nil
    end

    it "stores unknown attributes" do
      obj = described_class.new(foo: 1)
      expect(obj.foo).to eq 1
    end

    describe "inherited attributes" do
      let(:class_b) do
        Class.new(class_a) do
          add_attribute :bdellium
        end
      end

      let(:class_c) do
        Class.new(class_b) do
          add_attribute :czar
        end
      end

      it "collects the attributes from all the parent classes" do
        c = class_c.new
        c.aisle = "a"
        c.bdellium = "b"
        c.czar = "c"
        expect(c.attributes).to eq({ "aisle" => "a", "bdellium" => "b", "czar" => "c" })
      end
    end

    describe "add_attribute" do
      it "only lets you set an attribute once" do
        class_a.add_attribute :one
        class_a.add_attribute :one
        expect(class_a.attributes.count { |k| k == :one }).to eq 1
      end

      it "only takes the last options set for the attribute" do
        class_a.add_attribute :one, json_key: "one"
        class_a.add_attribute :one
        ser_options = class_a.instance_variable_get(:@serialization_options)
        expect(ser_options.map { |_, v| v.keys }.flatten.count { |k| k == :one }).to eq 0
      end
    end

    describe "#add_attributes" do
      let(:subclass) { Class.new(described_class) }

      it "adds attributes" do
        subclass.add_attributes(:one)
        model = subclass.new
        model.one = 1
        expect(model.one).to eq 1
      end

      it "returns attributes" do
        subclass.add_attributes(:one, :two)
        model = subclass.new
        model.one = 1
        model.two = 2
        expect(model.attributes).to eq({ "one" => 1, "two" => 2 })
      end

      it "sets attributes" do
        subclass.add_attributes(:one, :two)
        model = subclass.new
        model.attributes = { "one" => 1, "two" => 2 }
        expect(model.one).to eq 1
        expect(model.two).to eq 2
      end

      it "sets attributes from symbol" do
        subclass.add_attributes(:one, :two)
        model = subclass.new
        model.attributes = { one: 1, two: 2 }
        expect(model.one).to eq 1
        expect(model.two).to eq 2
      end

      it "only sets the attributes sent" do
        subclass.add_attributes(:one, :two)
        model = subclass.new
        model.two = 2
        model.attributes = { one: 1 }
        expect(model.one).to eq 1
        expect(model.two).to eq 2
      end

      it "only lets you set an attribute once" do
        subclass.add_attributes :one
        subclass.add_attributes :one
        expect(subclass.attributes.count { |k| k == :one }).to eq 1
      end
    end

    describe "attributes" do
      let(:class_two) do
        Class.new(described_class) do
          add_attribute :a
        end
      end

      let(:forty_two_converter) do
        Class.new do
          class << self
            def to_json_value(_)
              42
            end

            def from_json_value(_)
              42
            end
          end
        end
      end

      let(:sample_class) do
        Class.new(described_class) do
          add_attribute :uno
          add_attribute :one, json_key: "@one"
          add_attribute :two, relation: "IMS::LTI::Models::Two"
          add_attribute :three, json_converter: "IMS::LTI::Models::FortyTwoConverter"
          add_attribute :four, json_converter: "IMS::LTI::Models::FortyTwoConverter", json_key: "@four"
        end
      end

      before do
        stub_const("IMS::LTI::Models::Two", class_two)
        stub_const("IMS::LTI::Models::FortyTwoConverter", forty_two_converter)
      end

      it "creates an attribute with no options" do
        model = sample_class.new
        model.uno = 1
        expect(model.uno).to eq 1
      end

      describe "#as_json" do
        it "serializes to custom json keys" do
          model = sample_class.new
          model.one = "one"
          json = model.as_json
          expect(json["@one"]).to eq "one"
        end

        it "serializes relations" do
          model = sample_class.new
          two = class_two.new
          two.a = "a"
          model.two = two
          json = model.as_json
          expect(json["two"]["a"]).to eq "a"
        end

        it "converts attributes" do
          model = sample_class.new
          model.three = "what is the answer to life the universe and everything?"

          expect(FortyTwoConverter).to receive(:to_json_value)
            .with("what is the answer to life the universe and everything?").and_return(42)
          json = model.as_json
          expect(json["three"]).to eq 42
        end

        it "handles conversions, and json keys" do
          model = sample_class.new
          model.four = "what is the answer to life the universe and everything?"

          expect(FortyTwoConverter).to receive(:to_json_value)
            .with("what is the answer to life the universe and everything?").and_return(42)
          json = model.as_json
          expect(json["@four"]).to eq 42
        end

        it "handles nil json_key values" do
          model = sample_class.new
          expect(model.as_json.keys).not_to include "@one"
        end
      end

      describe "#from_json" do
        it "decodes encoded json" do
          encoded_json = "%7B%22two%22%3A%20%7B%22a%22%3A%20%22a%22%7D%7D"
          model = sample_class.new.from_json(encoded_json)
          expect(model.two.a).to eq "a"
        end

        it "deserializes json with json key mappings" do
          model = sample_class.new.from_json('{"@one":1}')
          expect(model.one).to eq 1
        end

        it "deserializes json with relations" do
          model = sample_class.new.from_json('{"two": {"a": "a"}}')
          expect(model.two.a).to eq "a"
        end

        it "converts json values back to ruby objects" do
          expect(FortyTwoConverter).to receive(:from_json_value)
            .with("what is the answer to life the universe and everything?").and_return(42)
          model = sample_class.new.from_json('{"three": "what is the answer to life the universe and everything?"}')
          expect(model.three).to eq 42
        end

        it "handles conversions and json keys" do
          expect(FortyTwoConverter).to receive(:from_json_value)
            .with("what is the answer to life the universe and everything?").and_return(42)
          model = sample_class.new.from_json('{"@four": "what is the answer to life the universe and everything?"}')
          expect(model.four).to eq 42
        end

        it "should only convert things in the json" do
          model = sample_class.new.from_json('{"@one":1}')
          expect(model.attributes.values).to eq [1]
        end

        it "handles arrays of items" do
          model = sample_class.new.from_json('{"two": [{"a": "a"}, {"a": "b"}]}')
          expect(model.two.count).to eq 2
        end

        context "with an inherited class" do
          let(:test_subclass) do
            Class.new(sample_class) do
              add_attribute :dos
              add_attribute :tres, json_key: @tres
            end
          end

          it "handles subclassing" do
            model = test_subclass.new.from_json('{"@one":1, "two": {"a": "a"}}')
            expect(model.one).to eq 1
            expect(model.two.a).to eq "a"
          end

          it "lets you add methods ad-hoc to parent classes" do
            sample_class.add_attribute :sample
            obj = test_subclass.new(sample: "123")
            expect(obj.as_json).to eq({ "sample" => "123" })
          end
        end
      end

      describe "#self.from_json" do
        it "deserializes json with json key mappings" do
          model = sample_class.from_json('{"@one":1}')
          expect(model.one).to eq 1
        end

        it "handles arrays of items" do
          model = sample_class.from_json('{"two": [{"a": "a"}, {"a": "b"}]}')
          expect(model.two.count).to eq 2
        end
      end

      describe "ext_ methods" do
        it "pareses ext_ json" do
          obj = sample_class.from_json({ ext_custom_field: 123 }.to_json)
          expect(obj.instance_variable_get(:@ext_attributes)).to eq({ ext_custom_field: 123 })
        end

        it "convert ext_ attributes back to json" do
          obj = sample_class.new
          obj.instance_variable_set(:@ext_attributes, { ext_custom_field: 456 })
          expect(obj.to_json).to eq '{"ext_custom_field":456}'
        end

        it "sets ext_ attributes via method call" do
          obj = sample_class.new
          obj.ext_custom_field = 789
          expect(obj.instance_variable_get(:@ext_attributes)).to eq({ ext_custom_field: 789 })
        end

        it "returns ext_ attributes via method call" do
          obj = sample_class.new
          obj.instance_variable_set(:@ext_attributes, { ext_custom_field: 456 })
          expect(obj.ext_custom_field).to eq 456
        end
      end

      context "with unknown methods" do
        it "parses unknown json" do
          obj = sample_class.from_json({ unknown_custom_field: 123 }.to_json)
          expect(obj.unknown_custom_field).to eq 123
        end

        it "convert unknown attributes back to json" do
          obj = sample_class.new(unknown_custom_field: 456)
          expect(obj.to_json).to eq '{"unknown_custom_field":456}'
        end

        it "sets/gets unknown attributes via method call" do
          obj = sample_class.new
          obj.unknown_custom_field = 789
          expect(obj.unknown_custom_field).to eq 789
        end

        describe "dynamic method handling" do
          let(:obj) { sample_class.new(unknown_custom_field: 1) }

          it "responds to ext_ methods" do
            expect(obj).to respond_to(:ext_anything)
            expect(obj).to respond_to(:ext_anything=)
          end

          it "responds to stored unknown attributes" do
            expect(obj).to respond_to(:unknown_custom_field)
          end

          it "responds to unknown attribute setters" do
            expect(obj).to respond_to(:other_field=)
          end

          it "does not respond to unrelated methods" do
            expect(obj).not_to respond_to(:never_stored)
            expect(obj).not_to respond_to(:marshal_dump)
            expect(obj).not_to respond_to(:marshal_load)
          end

          it "returns nil when reading an unknown attribute that was never stored" do
            expect(obj.never_stored).to be_nil
          end

          it "round-trips through Marshal" do
            contact = Contact.new(email: "a@example.com", unknown_custom_field: 1)
            copy = Marshal.load(Marshal.dump(contact))
            expect(copy.email).to eq "a@example.com"
            expect(copy.unknown_custom_field).to eq 1
          end
        end
      end
    end
  end
end
