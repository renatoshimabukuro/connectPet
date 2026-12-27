require "test_helper"
require_relative "../helpers/records"

class MessagesControllerTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers
  include Records

  setup do
    @owner = create_user("owner", "owner")
    vet = create_vet("vet")
    @chat = create_chat(@owner, vet, create_pet(@owner, "Mochi"))
    @stranger = create_user("stranger", "owner")
  end

  def send_message(as_user)
    post user_chat_messages_path(as_user, @chat), params: { message: { contents: "Hello" } }
  end

  test "participant can send a message" do
    sign_in @owner

    assert_difference "Message.count", 1 do
      send_message(@owner)
    end
  end

  test "stranger cannot post into the chat" do
    sign_in @stranger

    assert_no_difference "Message.count" do
      send_message(@stranger)
    end
    assert_response :not_found
  end

  test "stranger cannot post as a participant" do
    sign_in @stranger

    assert_no_difference "Message.count" do
      send_message(@owner)
    end
    assert_redirected_to root_path
  end
end
