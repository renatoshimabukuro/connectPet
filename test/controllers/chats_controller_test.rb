require "test_helper"
require_relative "../helpers/records"

class ChatsControllerTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers
  include Records

  setup do
    @owner = create_user("owner", "owner")
    @vet = create_vet("vet")
    @pet = create_pet(@owner, "Mochi")
    @chat = create_chat(@owner, @vet, @pet)
    @stranger = create_user("stranger", "owner")
  end

  test "owner can open their inbox and chat" do
    sign_in @owner

    get user_chats_path(@owner)
    assert_response :success

    get user_chat_path(@owner, @chat)
    assert_response :success
  end

  test "another user's inbox is blocked" do
    sign_in @stranger
    get user_chats_path(@owner)

    assert_redirected_to root_path
  end

  test "another user's chat cannot be opened or unarchived" do
    @chat.archive!
    sign_in @stranger

    get user_chat_path(@stranger, @chat)
    assert_redirected_to user_chats_path(@stranger)

    patch unarchive_user_chat_path(@stranger, @chat)
    assert Chat.unscoped.find(@chat.id).archived?
  end

  test "archived view leaves out other people's chats" do
    @chat.archive!
    sign_in @stranger
    get user_chats_path(@stranger, archived: true)

    assert_response :success
    assert_select ".msg-card", 0
  end

  test "owner cannot start a chat about someone else's pet" do
    sign_in @stranger

    assert_no_difference "Chat.unscoped.count" do
      post user_chats_path(@stranger), params: { chat: {
        vet_id: @vet.id, pet_id: @pet.id, messages_attributes: { "0" => { contents: "Hi" } }
      } }
    end
    assert_response :not_found
  end
end
