class JoinsController < ApplicationController
  before_action :set_test_session

  def show
    @participant = @test_session.participant_for(session)
    @available_students = available_students
    render layout: "student"
  end

  def create
    if @test_session.lobby?
      participant = build_participant

      if participant.save
        @test_session.remember_participant!(session, participant)
        Turbo::StreamsChannel.broadcast_refresh_to(@test_session)
        Turbo::StreamsChannel.broadcast_replace_to(
          @test_session,
          target: view_context.dom_id(@test_session, :lobby_stats),
          partial: "test_sessions/lobby_stats",
          locals: { test_session: @test_session.reload }
        )
        redirect_to join_path(@test_session.join_token), notice: "Подключение выполнено."
      else
        @participant = participant
        @available_students = available_students
        render :show, layout: "student", status: :unprocessable_entity
      end
    else
      redirect_to join_path(@test_session.join_token), alert: "Тестирование уже запущено."
    end
  end

  private

  def set_test_session
    @test_session = TestSession.includes(assessment: { questions: :answer_options }, school_class: :students, session_participants: :student).find_by!(join_token: params[:token])
  end

  def available_students
    return [] unless @test_session.participant_mode == "class_select" && @test_session.school_class.present?

    taken_ids = @test_session.session_participants.where.not(student_id: nil).pluck(:student_id)
    @test_session.school_class.students.where.not(id: taken_ids)
  end

  def build_participant
    case @test_session.participant_mode
    when "class_select"
      student = @test_session.school_class.students.find_by(id: params[:student_id])
      @test_session.session_participants.new(
        student:,
        display_name: student&.name,
        joined_at: Time.current
      )
    when "anonymous"
      @test_session.session_participants.new(
        anonymous: true,
        joined_at: Time.current
      )
    else
      @test_session.session_participants.new(
        display_name: params[:display_name].to_s.strip,
        joined_at: Time.current
      )
    end
  end
end
