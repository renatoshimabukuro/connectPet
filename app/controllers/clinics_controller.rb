class ClinicsController < ApplicationController
  before_action :set_user, only: [:new, :create]
  before_action :set_own_clinic, only: [:edit, :update, :destroy]

  def index
    if params[:query].present?
      @clinics = Clinic.search_by_clinic(params[:query])
    else
      @clinics = Clinic.all
    end
  end

  def show
    @clinic = Clinic.find(params[:id])
  end

  def new
    @clinic = Clinic.new
    set_form_options
  end

  def edit
    set_form_options
  end

  def create
    if current_user.clinic.present?
      redirect_to user_chats_path, alert: "You already have a clinic"
      return
    end

    @clinic = current_user.build_clinic(clinic_params)

      if @clinic.save
        redirect_to user_chats_path(current_user), notice: "Clinic was registered successfully"
      else
        set_form_options
        render :new, status: :unprocessable_entity
      end
  end

  def update
    if @clinic.update(clinic_params)
      redirect_to @clinic, notice: "Clinic was updated"
    else
      @user = current_user
      set_form_options
      render :new, status: :unprocessable_entity
    end
  end

  def destroy
    @clinic.destroy
    redirect_to clinics_path, notice: "Clinic was deleted", status: :see_other
  end

  private

  def clinic_params
    params.require(:clinic).permit(:clinic_name, :contact, :address, species: [], field: [], languages: [])
  end

  def set_form_options
    @fields = ["emergency care", "surgery", "dentistry", "dermatology", "oncology", "internal medicine", "ophthalmology"]
    @languages = ["English", "日本語", "Português"]
  end

  def set_own_clinic
    @clinic = Clinic.find(params[:id])

    if @clinic.user != current_user
      redirect_to root_path, alert: "Unauthorized access."
    end
  end

  def set_user
    @user = User.find(params[:user_id])

    if @user != current_user
      redirect_to root_path, alert: "Unauthorized access."
    end
  end
end
