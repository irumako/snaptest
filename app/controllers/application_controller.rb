class ApplicationController < ActionController::Base
  # Only allow modern browsers supporting webp images, web push, badges, import maps, CSS nesting, and CSS :has.
  allow_browser versions: :modern

  # Changes to the importmap will invalidate the etag for HTML responses
  stale_when_importmap_changes

  include ActionView::RecordIdentifier

  before_action :set_current_teacher
  helper_method :current_teacher, :teacher_signed_in?

  private

  def current_teacher
    @current_teacher ||= Teacher.find_by(id: session[:teacher_id])
  end

  def teacher_signed_in?
    current_teacher.present?
  end

  def require_teacher!
    return if teacher_signed_in?

    redirect_to new_session_path, alert: "Войдите как учитель."
  end

  def set_current_teacher
    Current.teacher = current_teacher
  end
end
