module ApplicationHelper
  def format_duration(total_seconds, short: false)
    seconds = total_seconds.to_i
    return "0 secs" unless seconds.positive?

    hours, remainder = seconds.divmod(3600)
    minutes, secs    = remainder.divmod(60)

    if short
      [ [ hours, "h" ], [ minutes, "m" ], [ secs, "s" ] ]
        .select { |count, _| count.positive? }
        .join(" ")
    else
      [ [ hours, "hr" ], [ minutes, "min" ], [ secs, "sec" ] ]
        .select { |count, _| count.positive? }
        .map    { |count, unit| "#{count} #{unit}#{'s' unless count == 1}" }
        .join(" ")
    end
  end
end
