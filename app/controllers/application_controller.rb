class ApplicationController < ActionController::Base
  include Pundit::Authorization
  before_action :authenticate_user!

  def after_sign_in_path_for(resource)
    if resource.vet?
      if resource.clinic.nil?
        new_user_clinic_path(resource)
      else
        user_chats_path(resource)
      end

    elsif resource.owner?
      if resource.pets.empty?
        new_user_pet_path(resource)
      else
        user_pets_path(resource)
      end

    else
      root_path
    end
  end

  protected

  def configure_permitted_parameters
    devise_parameter_sanitizer.permit(:sign_up, keys: [:role, :first_name, :last_name, :country, :city])
  end
end
