# frozen_string_literal: true

module IMS::LTI::Models::ContentItems
  describe LtiLinkItem do
    it "inherits from ContentItem" do
      subject.id = 123
      expect(subject.id).to eq 123
    end
  end
end
