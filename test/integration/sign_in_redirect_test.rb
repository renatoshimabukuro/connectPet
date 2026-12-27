require "test_helper"

class SignInRedirectTest < ActionDispatch::IntegrationTest
  setup do
    @vet = User.create!(email: "vet@example.com", password: "password", role: "vet",
                        first_name: "Val", last_name: "Vet")
  end

  def log_in
    post user_session_path, params: { user: { email: @vet.email, password: "password" } }
  end

  test "vet without a clinic is sent to the clinic form" do
    log_in

    assert_redirected_to new_user_clinic_path(@vet)
  end

  test "vet with a clinic is sent to their chats" do
    @vet.create_clinic!(clinic_name: "Paws", contact: "03-1234-5678", field: ["surgery"])
    log_in

    assert_redirected_to user_chats_path(@vet)
  end
end
