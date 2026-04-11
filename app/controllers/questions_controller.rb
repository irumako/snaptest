class QuestionsController < ApplicationController
  before_action :require_teacher!
  before_action :set_assessment
  before_action :set_question, only: %i[edit update destroy]

  def new
    @question = @assessment.questions.new(kind: "single_choice", position: @assessment.questions.count + 1)
    build_option_slots
  end

  def create
    @question = @assessment.questions.new(question_params)
    @question.position = @assessment.questions.count + 1 if @question.position.blank?

    if @question.save
      redirect_to test_path(@assessment), notice: "Вопрос добавлен."
    else
      build_option_slots
      render :new, status: :unprocessable_entity
    end
  end

  def edit
    build_option_slots
    @question.image_urls_text = @question.media_gallery.join("\n")
  end

  def update
    if @question.update(question_params)
      redirect_to test_path(@assessment), notice: "Вопрос обновлен."
    else
      build_option_slots
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @question.destroy
    @assessment.questions.order(:position).each.with_index(1) { |question, index| question.update_column(:position, index) }
    redirect_to test_path(@assessment), notice: "Вопрос удален."
  end

  private

  def set_assessment
    @assessment = current_teacher.assessments.find(params[:test_id])
  end

  def set_question
    @question = @assessment.questions.includes(:answer_options).find(params[:id])
  end

  def build_option_slots
    present = @question.answer_options.reject(&:marked_for_destruction?).size
    (4 - present).times do
      @question.answer_options.build(position: @question.answer_options.size + 1)
    end
  end

  def question_params
    params.require(:question).permit(
      :body,
      :kind,
      :position,
      :correct_text_answer,
      :time_limit_seconds,
      :video_url,
      :image_urls_text,
      answer_options_attributes: %i[id content correct position _destroy]
    )
  end
end
