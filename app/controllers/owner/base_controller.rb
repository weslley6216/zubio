class Owner::BaseController < ApplicationController
  include Owner::CurrentOwner

  class_attribute :panel_section, instance_writer: false
  class_attribute :panel_subtitle, instance_writer: false

  before_action :require_owner_session!
  before_action :enforce_onboarding_gate

  private

  def require_owner_session!
    redirect_to new_owner_session_path unless current_owner
  end

  def enforce_onboarding_gate
    redirect_to owner_onboarding_path unless ActsAsTenant.current_tenant.onboarding_completed?
  end

  def out_of_hours(day, appointments)
    return Set.new unless current_owner.professional

    Professional::Availability.new(professional: current_owner.professional, dates: day..day).outside_hours(appointments).to_set
  end
end
