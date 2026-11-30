# frozen_string_literal: true

require "spec_helper"

module IMS::LTI::Models
  describe ProductInstance do
    it "serializes to JSON" do
      subject.guid = "my_guid"
      subject.product_info = instance_double(ProductInfo, as_json: { "json_key" => "json_value" })
      subject.service_owner = instance_double(ServiceOwner, as_json: { "json_key" => "json_value" })
      subject.service_provider = instance_double(ServiceProvider, as_json: { "json_key" => "json_value" })
      subject.support = instance_double(Contact, as_json: { "json_key" => "json_value" })
      expect(subject.as_json).to eq({
                                      "guid" => "my_guid",
                                      "product_info" => { "json_key" => "json_value" },
                                      "service_owner" => { "json_key" => "json_value" },
                                      "service_provider" => { "json_key" => "json_value" },
                                      "support" => { "json_key" => "json_value" }
                                    })
    end
  end
end
