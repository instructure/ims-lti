# frozen_string_literal: true

require "spec_helper"

module IMS::LTI::Models::Messages
  describe RequestMessage do
    it "returns recommended param names" do
      expect(described_class.recommended_params).to eq %i[user_id
                                                          roles
                                                          launch_presentation_document_target
                                                          launch_presentation_width
                                                          launch_presentation_height]
    end

    it "returns optional param names" do
      expect(described_class.optional_params).to eq %i[launch_presentation_locale launch_presentation_css_url]
    end

    it "returns deprecated param names" do
      expect(described_class.deprecated_params).to eq []
    end

    describe "parameters" do
      let(:custom_message_class) do
        Class.new(RequestMessage) do
          add_deprecated_params :foo
        end
      end

      subject(:message) do
        custom_message_class.new(lti_version: "1", user_id: 3, launch_presentation_locale: "en", foo: "bar")
      end

      it "returns all the supported params" do
        expect(message.parameters).to eq({ "lti_version" => "1",
                                           "user_id" => 3,
                                           "launch_presentation_locale" => "en",
                                           "foo" => "bar" })
      end

      it "returns the required params" do
        expect(message.required_params).to eq({ "lti_version" => "1" })
      end

      it "returns the recommended params" do
        expect(message.recommended_params).to eq({ "user_id" => 3 })
      end

      it "returns the deprecated params" do
        expect(message.deprecated_params).to eq({ "foo" => "bar" })
      end
    end
  end
end
