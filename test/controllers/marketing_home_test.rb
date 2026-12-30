require "test_helper"

class MarketingHomeTest < ActionDispatch::IntegrationTest
  test "countdown and header date roll over to next year's first advent together" do
    assert_hero Time.utc(2026, 11, 29, 12), countdown: "Noch 0 Tage bis zum", date: "29.11.2026"
    assert_hero Time.utc(2026, 12, 30, 12), countdown: "Noch 333 Tage bis zum", date: "28.11.2027"
  end

  test "countdown uses the singular on the day before" do
    assert_hero Time.utc(2026, 11, 28, 12), countdown: "Noch 1 Tag bis zum", date: "29.11.2026"
  end

  test "header date has no leading zeros" do
    assert_hero Time.utc(2028, 12, 1, 12), countdown: "Noch 2 Tage bis zum", date: "3.12.2028"
  end

  private

  def assert_hero(time, countdown:, date:)
    travel_to time do
      get root_path
      assert_response :success
      assert_equal countdown, css_select("[data-hero] p").first.text.squish
      # Large lockup and minimized bar.
      header = css_select("header .navbar-start").text
      assert_equal [ date, date ], header.scan(/\d+\.\d+\.\d{4}/)
      assert_select "h3", text: /Ersten Advent\s+#{date.last(4)}/
    end
  end
end
