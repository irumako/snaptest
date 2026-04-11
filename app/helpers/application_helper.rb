module ApplicationHelper
  def app_shell_class
    [
      controller_name.dasherize,
      action_name.dasherize,
      ("app-shell--guest" unless teacher_signed_in?)
    ].compact.join(" ")
  end

  def page_title(value = nil)
    value ? content_for(:title, value) : content_for(:title)
  end

  def status_badge(text, tone)
    content_tag(:span, text, class: "badge badge--#{tone}")
  end

  def participant_mode_label(test_session)
    {
      "class_select" => "Выбор из класса",
      "manual_name" => "Ручной ввод имени",
      "anonymous" => "Анонимно"
    }.fetch(test_session.participant_mode)
  end

  def nav_link_class(*paths)
    current = paths.any? { |path| current_page?(path) }
    ["nav-link", ("nav-link--active" if current)].compact.join(" ")
  end

  def session_status_label(test_session)
    {
      "lobby" => "Сбор участников",
      "in_progress" => "Идет тест",
      "finished" => "Завершен"
    }.fetch(test_session.status)
  end

  def russian_count(count, one, few, many)
    remainder_10 = count % 10
    remainder_100 = count % 100
    form =
      if remainder_10 == 1 && remainder_100 != 11
        one
      elsif remainder_10.between?(2, 4) && !remainder_100.between?(12, 14)
        few
      else
        many
      end

    "#{count} #{form}"
  end

  def render_qr_svg(text)
    qr = RQRCode::QRCode.new(text)
    qr.as_svg(
      offset: 0,
      color: "111827",
      shape_rendering: "crispEdges",
      module_size: 10,
      standalone: true
    ).html_safe
  end
end
