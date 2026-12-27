require "test_helper"
require_relative "../helpers/records"

class LogsControllerTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers
  include Records

  setup do
    @owner = create_user("owner", "owner")
    @pet = create_pet(@owner, "Mochi")
    @log = @pet.logs.create!(date: Date.new(2026, 1, 1))
    @stranger = create_user("stranger", "owner")
  end

  test "owner can view their pet's logs" do
    sign_in @owner
    get user_pet_logs_path(@owner, @pet)

    assert_response :success
  end

  test "stranger cannot view, delete or export through the owner's URL" do
    sign_in @stranger

    get user_pet_logs_path(@owner, @pet)
    assert_redirected_to root_path

    assert_no_difference "Log.count" do
      delete user_pet_log_path(@owner, @pet, @log)
    end

    post export_user_pet_logs_path(@owner, @pet)
    assert_redirected_to root_path
  end

  test "stranger cannot reach the pet through their own URL" do
    sign_in @stranger
    get user_pet_logs_path(@stranger, @pet)

    assert_response :not_found
  end
end
