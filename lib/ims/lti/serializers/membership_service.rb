# frozen_string_literal: true

module IMS::LTI::Serializers
  module MembershipService
    require_relative 'membership_service/agent_serializer'
    require_relative 'membership_service/container_serializer'
    require_relative 'membership_service/context_serializer'
    require_relative 'membership_service/lis_membership_container_serializer'
    require_relative 'membership_service/lis_person_serializer'
    require_relative 'membership_service/membership_serializer'
    require_relative 'membership_service/organization_serializer'
    require_relative 'membership_service/page_serializer'
    require_relative 'membership_service/person_serializer'
  end
end
