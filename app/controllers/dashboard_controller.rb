class DashboardController < ApplicationController
  before_action :require_teacher!

  def show
    @tests = current_teacher.assessments.order(updated_at: :desc).limit(4)
    @school_classes = current_teacher.school_classes.order(updated_at: :desc).limit(4)
    @recent_sessions = current_teacher.test_sessions.includes(:assessment, :school_class).recent_first.limit(5)
  end
end
