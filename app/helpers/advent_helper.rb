module AdventHelper
  # The upcoming First Advent, which is today on the day itself.
  def next_first_advent(today = today_in_bern)
    advent = first_advent(today.year)
    advent < today ? first_advent(today.year + 1) : advent
  end

  def days_until_first_advent(today = today_in_bern)
    (next_first_advent(today) - today).to_i
  end

  # Without leading zeros, as on the printed posters: "1.12.2024".
  def next_first_advent_label
    next_first_advent.strftime("%-d.%-m.%Y")
  end

  private

  def today_in_bern
    Time.current.in_time_zone("Europe/Zurich").to_date
  end

  # The fourth Sunday before Christmas Day always falls on 27 Nov – 3 Dec.
  def first_advent(year)
    earliest = Date.new(year, 11, 27)
    earliest + (-earliest.wday % 7)
  end
end
