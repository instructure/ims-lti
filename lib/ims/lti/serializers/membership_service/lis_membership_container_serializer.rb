# frozen_string_literal: true

module IMS::LTI::Serializers::MembershipService
  class LISMembershipContainerSerializer < IMS::LTI::Serializers::Base
    set_attribute :membership_predicate, key: :membershipPredicate
    has_serializable :membership_subject, key: :membershipSubject
    set_attribute :id, key: :@id
    set_attribute :context, key: :@context
    set_attribute :type, key: :@type
  end
end
