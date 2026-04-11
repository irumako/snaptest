class SessionAnswersController < ApplicationController
  before_action :set_test_session
  before_action :set_participant
  before_action :ensure_active_question!

  def create
    @question = @test_session.current_question
    @answer = SessionAnswer.find_or_initialize_by(session_participant: @participant, question: @question)
    @answer.assign_attributes(answer_params)

    if @answer.save
      broadcast_host_stage!
      respond_to do |format|
        format.turbo_stream
        format.html { redirect_to join_path(@test_session.join_token), notice: "Ответ сохранен." }
      end
    else
      @participant = @test_session.participant_for(session)
      render "joins/show", layout: "student", status: :unprocessable_entity
    end
  end

  private

  def set_test_session
    @test_session = TestSession.includes(assessment: { questions: :answer_options }).find(params[:test_session_id])
  end

  def set_participant
    @participant = @test_session.participant_for(session)
    return if @participant

    redirect_to join_path(@test_session.join_token), alert: "Сначала присоединитесь к тесту."
  end

  def ensure_active_question!
    return if @test_session.in_progress? && @test_session.current_question.present?

    redirect_to join_path(@test_session.join_token), alert: "Сейчас нельзя отправить ответ."
  end

  def answer_params
    params.require(:session_answer).permit(:answer_option_id, :text_response).merge(test_session: @test_session)
  end

  def broadcast_host_stage!
    Turbo::StreamsChannel.broadcast_replace_to(
      @test_session,
      target: view_context.dom_id(@test_session, :host_stage),
      partial: "test_sessions/host_stage",
      locals: { test_session: @test_session }
    )
  end
end


