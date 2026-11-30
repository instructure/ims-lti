# frozen_string_literal: true

require "spec_helper"

module IMS::LTI::Models
  describe ServiceProvider do
    it "serializes to JSON" do
      subject.id = "id_1"
      subject.guid = "my_guid"
      subject.timestamp = Time.parse("2014-05-16T09:30:16.338-06:00")
      subject.service_provider_name = instance_double(LocalizedName, as_json: { "json_key" => "json_value" })
      subject.description = instance_double(LocalizedText, as_json: { "json_key" => "json_value" })
      subject.support = instance_double(Contact, as_json: { "json_key" => "json_value" })

      json = subject.as_json
      timestamp = json.delete("timestamp")
      expect(timestamp.to_i).to eq Time.parse("2014-05-16T09:30:16.338-06:00").to_i
      expect(json).to eq({
                           "@id" => "id_1",
                           "guid" => "my_guid",
                           "service_provider_name" => { "json_key" => "json_value" },
                           "description" => { "json_key" => "json_value" },
                           "support" => { "json_key" => "json_value" }
                         })
    end
  end
end
