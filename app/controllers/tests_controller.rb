class TestsController < ApplicationController
  before_action :require_teacher!
  before_action :set_assessment, only: %i[show edit update destroy]

  def index
    @tests = current_teacher.assessments.includes(:questions).order(updated_at: :desc)
  end

  def show
    @questions = @assessment.questions.includes(:answer_options)
  end

  def new
    @assessment = current_teacher.assessments.new
  end

  def create
    @assessment = current_teacher.assessments.new(assessment_params)
    if @assessment.save
      redirect_to test_path(@assessment), notice: "Тест создан."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit; end

  def update
    if @assessment.update(assessment_params)
      redirect_to test_path(@assessment), notice: "Тест обновлен."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @assessment.destroy
    redirect_to tests_path, notice: "Тест удален."
  end

  private

  def set_assessment
    @assessment = current_teacher.assessments.find(params[:id])
  end

  def assessment_params
    params.require(:assessment).permit(:title, :description)
  end
end
