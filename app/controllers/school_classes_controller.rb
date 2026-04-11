class SchoolClassesController < ApplicationController
  before_action :require_teacher!
  before_action :set_school_class, only: %i[show edit update destroy statistics]

  def index
    @school_classes = current_teacher.school_classes.includes(:students).order(updated_at: :desc)
  end

  def show
    @students = @school_class.students
    @recent_sessions = @school_class.test_sessions.includes(:assessment).recent_first.limit(5)
  end

  def new
    @school_class = current_teacher.school_classes.new
  end

  def create
    @school_class = current_teacher.school_classes.new(school_class_params)

    if @school_class.save
      @school_class.sync_student_names!
      redirect_to school_class_path(@school_class), notice: "Класс создан."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
    @school_class.student_names_text = @school_class.students.map(&:name).join("\n")
  end

  def update
    @school_class.assign_attributes(school_class_params)

    if @school_class.save
      @school_class.sync_student_names!
      redirect_to school_class_path(@school_class), notice: "Класс обновлен."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @school_class.destroy
    redirect_to school_classes_path, notice: "Класс удален."
  end

  def statistics
    @participants = SessionParticipant.joins(:test_session)
      .where(student_id: @school_class.student_ids, test_sessions: { teacher_id: current_teacher.id })
      .includes(:student, :test_session)
  end

  private

  def set_school_class
    @school_class = current_teacher.school_classes.find(params[:id])
  end

  def school_class_params
    params.require(:school_class).permit(:name, :description, :student_names_text)
  end
end
