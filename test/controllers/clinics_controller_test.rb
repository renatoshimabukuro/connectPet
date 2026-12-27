require "test_helper"

class ClinicsControllerTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers

  setup do
    Species.create!(name: "Dog")
    @vet = create_vet("vet@example.com")
  end

  def create_vet(email)
    User.create!(email: email, password: "password", role: "vet",
                 first_name: "Val", last_name: "Vet")
  end

  def clinic_params(overrides = {})
    { clinic_name: "Paws", contact: "03-1234-5678", address: "12 Sakura Street",
      species: ["", "Dog"], field: ["", "surgery"], languages: ["", "English"] }.merge(overrides)
  end

  test "vet sees the new clinic form" do
    sign_in @vet
    get new_user_clinic_path(@vet)

    assert_response :success
    assert_select "input[type=checkbox][value=Dog]"
  end

  test "vet creates a clinic" do
    sign_in @vet

    assert_difference "Clinic.count", 1 do
      post user_clinics_path(@vet), params: { clinic: clinic_params }
    end
    assert_redirected_to user_chats_path(@vet)
    assert_equal ["Dog"], @vet.reload.clinic.species
  end

  test "form is shown again when no specialty is ticked" do
    sign_in @vet

    assert_no_difference "Clinic.count" do
      post user_clinics_path(@vet), params: { clinic: clinic_params(field: [""]) }
    end
    assert_response 422
    assert_select "form"
  end

  test "vet cannot open another user's form" do
    sign_in @vet
    get new_user_clinic_path(create_vet("other@example.com"))

    assert_redirected_to root_path
  end

  test "vet cannot update or delete another vet's clinic" do
    other = create_vet("other@example.com")
    clinic = other.create_clinic!(clinic_params)
    sign_in @vet

    patch user_clinic_path(@vet, clinic), params: { clinic: { clinic_name: "Taken" } }
    assert_redirected_to root_path
    assert_equal "Paws", clinic.reload.clinic_name

    assert_no_difference "Clinic.count" do
      delete user_clinic_path(@vet, clinic)
    end
  end

  test "clinic list shows the clinic address" do
    @vet.create_clinic!(clinic_params)
    sign_in @vet
    get clinics_path

    assert_response :success
    assert_select ".clinic-address", "12 Sakura Street"
  end
end
