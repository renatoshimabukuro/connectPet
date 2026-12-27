require "test_helper"

class ClinicTest < ActiveSupport::TestCase
  setup do
    @vet = User.create!(email: "vet@example.com", password: "password", role: "vet", first_name: "Val", last_name: "Vet")
  end

  def build_clinic(attributes = {})
      Clinic.new({ user: @vet, clinic_name: "Paws", contact: "03-1234-5678", address: "12 Sakura Street", species: ["Dog"], field: ["surgery"], languages: ["English"] }.merge(attributes))
  end

  test "is valid with all details" do
    assert build_clinic.valid?
  end

  test "requires at least one specialty" do
    clinic = build_clinic(field: [""])

    assert_not clinic.valid?
    assert clinic.errors[:field].any?
  end

  test "removes blank checkbox values" do
    clinic = build_clinic(species: ["", "Dog"], languages: ["", "English"])
    clinic.valid?

    assert_equal ["Dog"], clinic.species
    assert_equal ["English"], clinic.languages
  end

  test "can be found by address" do
    clinic = build_clinic
    clinic.save!

    assert_includes Clinic.search_by_clinic("Sakura"), clinic
  end
end
