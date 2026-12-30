require "test_helper"

class AdventHelperTest < ActionView::TestCase
  test "counts down to this year's first advent up to and including the day itself" do
    assert_equal 1, days_until_first_advent(Date.new(2026, 11, 28))
    assert_equal 0, days_until_first_advent(Date.new(2026, 11, 29))
  end

  test "rolls over to next year's first advent afterwards" do
    assert_equal 363, days_until_first_advent(Date.new(2026, 11, 30))
    assert_equal 333, days_until_first_advent(Date.new(2026, 12, 30))
  end

  test "handles the earliest and latest possible dates" do
    assert_equal 0, days_until_first_advent(Date.new(2022, 11, 27))
    assert_equal 0, days_until_first_advent(Date.new(2023, 12, 3))
  end

  test "uses the calendar day in Bern" do
    travel_to Time.utc(2026, 11, 28, 23, 30) do
      assert_equal 0, days_until_first_advent
    end
  end
end
