require "test_helper"

class ShowcasesControllerTest < ActionDispatch::IntegrationTest
  test "renders the new showcase form" do
    get new_showcase_path

    assert_response :success
  end

  test "creates a showcase" do
    assert_difference "Showcase.count", 1 do
      post showcases_path, params: { showcase: { title: "Label Showcase", location: "Club" } }
    end

    assert_redirected_to root_path
  end
end
