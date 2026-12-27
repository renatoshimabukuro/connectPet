class ChatsController < ApplicationController
  # All actions require user
  before_action :require_own_account
  before_action :set_chat, only: [:show, :archive, :unarchive]

  def index
    if params[:archived] == "true"
      @chats = Chat.archived.for_user(@user).includes(:pet)
      @is_archived_view = true
      @chat_title = "Archived Chats"
    else
      @chats = Chat.for_user(@user).includes(:pet)
      @is_archived_view = false
      @chat_title = "Inbox"
    end
  end

  def show
    # after set chat
    # messages shown by order
    @messages = @chat.messages.includes(:user).order(:created_at)
    @message = @chat.messages.build
    @pet = @chat.pet
    @friendship = Friendship.find_by(owner: @chat.owner, vet: @chat.vet, pet: @pet)
  end

  def new
    @chat = Chat.new
    @chat.vet_id = params[:vet_id] if params[:vet_id].present?
    @clinic_id = params[:clinic_id] if params[:clinic_id].present?
    @chat.messages.build
  end

  def create
    if @user.role == "owner"
      owner = @user
      vet = User.vet.find(chat_params[:vet_id])
      pet = @user.pets.find(chat_params[:pet_id])
    else
      vet = @user
      pet = Pet.where(id: Friendship.where(vet: @user).select(:pet_id)).find(chat_params[:pet_id])
      owner = pet.user
    end

    @chat = Chat.find_by(
      owner: owner,
      vet: vet,
      pet: pet
    )
    unless @chat
      @chat = Chat.create!(
        owner: owner,
        vet: vet,
        pet: pet
      )
      @friendship = Friendship.create!(
        owner: owner,
        pet: pet,
        vet: vet
      )
    end

    message_attrs = chat_params[:messages_attributes]&.values&.first
    @message = @chat.messages.build(message_attrs.merge(user: current_user))

    if @message.save
      redirect_to user_chat_path(@user, @chat)
    else
      @chat.messages = [@message]
      render :new, status: :unprocessable_entity
    end
  end

  def archive
    @chat.archive!
    redirect_to user_chats_path, notice: "Chat was successfully archived."
  end

  def unarchive
    @chat.update(archived: false)
    redirect_to user_chats_path(current_user, archived: true), notice: "Chat was restored."
  end

  private

  def set_chat
    @chat = Chat.unscoped.for_user(@user).find_by(id: params[:id])

    redirect_to user_chats_path(@user), alert: "Chat not found" unless @chat
  end

  def chat_params
    params.require(:chat).permit(:vet_id, :pet_id, messages_attributes: [:contents, :file])
  end

  def message_params
    params.require(:chat).require(:messages_attributes).permit(:contents)
  end
end
