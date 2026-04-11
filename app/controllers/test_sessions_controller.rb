class TestSessionsController < ApplicationController
  before_action :require_teacher!
  before_action :set_test_session, only: %i[show host results start next_question finish]

  def index
    @test_sessions = current_teacher.test_sessions.includes(:assessment, :school_class).recent_first
  end

  def show
    redirect_to host_test_session_path(@test_session)
  end

  def new
    @test_session = current_teacher.test_sessions.new(assessment_id: params[:test_id])
    load_form_data
  end

  def create
    @test_session = current_teacher.test_sessions.new(test_session_params)
    if @test_session.save
      redirect_to host_test_session_path(@test_session), notice: "Сессия создана."
    else
      load_form_data
      render :new, status: :unprocessable_entity
    end
  end

  def host
    @participant = nil
    render layout: "projector"
  end

  def results
    @participants = @test_session.session_participants.includes(:student, :session_answers).order(:created_at)
  end

  def start
    if @test_session.assessment.questions.none?
      redirect_to host_test_session_path(@test_session), alert: "Добавьте в тест хотя бы один вопрос."
      return
    end

    @test_session.start!
    broadcast_test_session!
    redirect_to host_test_session_path(@test_session), notice: "Тестирование началось."
  end

  def next_question
    if stale_auto_transition?
      redirect_to host_test_session_path(@test_session)
      return
    end

    @test_session.advance!
    broadcast_test_session!
    redirect_to host_test_session_path(@test_session), notice: (@test_session.finished? ? "Тест завершен." : "Переход к следующему вопросу.")
  end

  def finish
    @test_session.finish!
    broadcast_test_session!
    redirect_to results_test_session_path(@test_session), notice: "Сессия завершена."
  end

  private

  def set_test_session
    @test_session = current_teacher.test_sessions.includes(assessment: { questions: :answer_options }, school_class: :students).find(params[:id])
  end

  def load_form_data
    @tests = current_teacher.assessments.order(:title)
    @school_classes = current_teacher.school_classes.order(:name)
  end

  def test_session_params
    params.require(:test_session).permit(:assessment_id, :school_class_id, :participant_mode)
  end

  def broadcast_test_session!
    Turbo::StreamsChannel.broadcast_refresh_to(@test_session)
    Turbo::StreamsChannel.broadcast_replace_to(
      @test_session,
      target: view_context.dom_id(@test_session, :host_stage),
      partial: "test_sessions/host_stage",
      locals: { test_session: @test_session }
    )
    Turbo::StreamsChannel.broadcast_replace_to(
      @test_session,
      target: view_context.dom_id(@test_session, :lobby_stats),
      partial: "test_sessions/lobby_stats",
      locals: { test_session: @test_session }
    )
  end

  def stale_auto_transition?
    return false if params[:expected_question_position].blank?

    params[:expected_question_position].to_i != @test_session.current_question_position
  end
end


