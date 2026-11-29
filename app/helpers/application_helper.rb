module ApplicationHelper
  def euros(cents)
    number_to_currency(cents.to_i / 100.0, unit: "€", format: "%u%n")
  end

  def status_badge(booking)
    tag.span(booking.status.humanize, class: "badge badge-#{booking.status}", id: dom_id(booking, :status))
  end
end
