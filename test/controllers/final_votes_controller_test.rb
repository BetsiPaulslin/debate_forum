require "test_helper"

class FinalVotesControllerTest < ActionDispatch::IntegrationTest
  test "should get create" do
    get final_votes_create_url
    assert_response :success
  end
end
