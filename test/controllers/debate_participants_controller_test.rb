require "test_helper"

class DebateParticipantsControllerTest < ActionDispatch::IntegrationTest
  test "should get create" do
    get debate_participants_create_url
    assert_response :success
  end

  test "should get destroy" do
    get debate_participants_destroy_url
    assert_response :success
  end
end
