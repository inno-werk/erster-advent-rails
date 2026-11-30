require "test_helper"

class MarketingStoresTest < ActionDispatch::IntegrationTest
  test "listing and detail require admin confirmation only" do
    businesses(:member).pending!
    get marketing_stores_path
    assert_select "a[href=?]", marketing_store_path(businesses(:member)), count: 0
    get marketing_store_path(businesses(:member))
    assert_redirected_to marketing_stores_path

    businesses(:member).confirmed!
    participation_for
    get marketing_stores_path
    assert_response :success
    assert_select "a[href=?]", marketing_store_path(businesses(:member))
    get marketing_store_path(businesses(:member))
    assert_response :success
  end

  test "category C cannot be accessed through list detail search or featured stores" do
    participation_for(category: "no_listing", paid: true)
    get marketing_stores_path(q: "Testgeschäft")
    assert_select "a[href=?]", marketing_store_path(businesses(:member)), count: 0
    get marketing_store_path(businesses(:member))
    assert_redirected_to marketing_stores_path
    get root_path
    assert_response :success
    assert_select "a[href=?]", marketing_store_path(businesses(:member)), count: 0
  end

  test "public store page shows phone and email only when the business opted in" do
    business = businesses(:member)
    business.update!(email: "laden@example.com", show_phone_publicly: false, show_email_publicly: false)
    participation_for

    get marketing_store_path(id: business.id)
    assert_response :success
    assert_no_match "031 123 45 67", response.body
    assert_select "a[href='mailto:laden@example.com']", count: 0

    business.update!(show_phone_publicly: true, show_email_publicly: true)
    get marketing_store_path(id: business.id)
    assert_match "031 123 45 67", response.body
    assert_select "a[href='mailto:laden@example.com']"
  end

  test "public store page shows the website without its scheme but links over https" do
    business = businesses(:member)
    business.update_column(:website, "https://example.ch/shop/")
    participation_for

    get marketing_store_path(id: business.id)
    assert_response :success
    assert_select "a[href='https://example.ch/shop/']", text: "example.ch/shop"
  end

  test "member can change public contact visibility in the store editor" do
    sign_in users(:member)
    get edit_app_mystore_path
    assert_select "input[type=checkbox][name='business[show_phone_publicly]']"
    assert_select "input[type=checkbox][name='business[show_email_publicly]']"

    patch app_mystore_path, params: { business: { show_phone_publicly: "1", show_email_publicly: "0" } }
    assert_redirected_to app_mystore_path
    business = businesses(:member).reload
    assert business.show_phone_publicly?
    assert_not business.show_email_publicly?
  end

  test "store list is shuffled per visit but stable across load-more pages" do
    10.times do |i|
      Business.create!(user: users(:other), business_name: "Laden #{i}", phone: "031 000 00 0#{i}", address: "Gasse #{i}, Bern",
                                       billing_address: "Gasse #{i}, Bern", map_link: "https://maps.google.com/?q=Bern", status: :confirmed)
    end
    expected = Business.publicly_visible.map { |business| marketing_store_path(id: business.id) }
    assert_operator expected.size, :>, Marketing::StoresController::STORES_PER_PAGE

    get marketing_stores_path
    assert_response :success
    first_page = css_select("#stores-list a").map { |a| a["href"] }.select { |href| expected.include?(href) }.uniq
    load_more = css_select("#stores-load-more a").first["href"]
    seed = Rack::Utils.parse_query(URI(load_more).query)["seed"]
    assert_predicate seed.to_i, :positive?

    get load_more
    assert_response :success
    second_page = css_select("a").map { |a| a["href"] }.select { |href| expected.include?(href) }.uniq

    assert_equal expected.sort, (first_page + second_page).sort
    assert_equal Business.publicly_visible.shuffled(seed).map { |business| marketing_store_path(id: business.id) }, first_page + second_page
  end
end
