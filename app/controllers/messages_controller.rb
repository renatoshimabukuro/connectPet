class MessagesController < ApplicationController
  # All actions require user
  before_action :require_own_account
  # All actions require chat
  before_action :set_chat

  def create
    @message = @chat.messages.build(message_params)
    @message.user = @user

    if @message.save
      redirect_to user_chat_path(@user, @chat)
    else
      @messages = @chat.messages.includes(:user)
      @pet = @chat.pet
      @friendship = Friendship.find_by(owner: @chat.owner, vet: @chat.vet, pet: @pet)
      render "chats/show", status: :unprocessable_entity
    end
  end

  private

  def set_chat
    @chat = Chat.unscoped.for_user(@user).find(params[:chat_id])
  end

  def message_params
    params.require(:message).permit(:contents, :file)
  end

end
