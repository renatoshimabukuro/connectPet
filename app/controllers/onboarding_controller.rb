class OnboardingController < ApplicationController
  def show
    if current_user.vet?
      redirect_to new_user_clinic_path(current_user) unless current_user.clinic
    else
      redirect_to new_user_pet_path(current_user) if current_user.pets.empty?
    end
  end
end
