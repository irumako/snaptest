class SessionsController < ApplicationController
  def new
    redirect_to root_path if teacher_signed_in?
  end

  def create
    teacher = Teacher.find_by(email: params[:email].to_s.downcase.strip)

    if teacher&.authenticate(params[:password])
      session[:teacher_id] = teacher.id
      redirect_to root_path, notice: "Вход выполнен."
    else
      flash.now[:alert] = "Неверный email или пароль."
      render :new, status: :unprocessable_entity
    end
  end

  def destroy
    reset_session
    redirect_to new_session_path, notice: "Вы вышли из аккаунта."
  end
end
