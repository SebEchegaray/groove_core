require "test_helper"

class HomeControllerTest < ActionDispatch::IntegrationTest
  test "renders a section for each content type" do
    get root_path

    assert_response :success
    assert_select ".homepage-section__title", count: 3
  end
end
