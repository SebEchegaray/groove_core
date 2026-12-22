require "test_helper"

class SessionsControllerTest < ActionDispatch::IntegrationTest
  test "renders the login form" do
    get login_path

    assert_response :success
    assert_select "input[name='user[username]']"
  end

  test "logs in with valid credentials" do
    post login_path, params: { user: { username: users(:one).username, password: "password" } }

    assert_redirected_to admin_dashboard_path
    assert_equal users(:one).id, session[:user_id]
  end

  test "rejects invalid credentials" do
    post login_path, params: { user: { username: users(:one).username, password: "wrong" } }

    assert_response :unprocessable_entity
    assert_nil session[:user_id]
    assert_select ".alert-danger", "Invalid username or password"
  end
end
