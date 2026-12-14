module ApplicationHelper
  def format_duration(total_seconds)
    seconds = total_seconds.to_i
    return "0secs" if seconds <= 0

    hours   = seconds / 3600
    minutes = (seconds % 3600) / 60
    secs    = seconds % 60

    parts = []
    parts << (hours == 1 ? "1 hr" : "#{hours}hrs") if hours > 0
    parts << (minutes == 1 ? "1min" : "#{minutes}mins") if minutes > 0
    parts << (secs == 1 ? "1sec" : "#{secs}secs") if secs > 0

    parts.join(" ")
  end
end
