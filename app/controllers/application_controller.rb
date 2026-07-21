class ApplicationController < ActionController::Base
  # Only allow modern browsers supporting webp images, web push, badges, import maps, CSS nesting, and CSS :has.
  allow_browser versions: :modern
  layout :layout_by_resource
  before_action :configure_permitted_parameters, if: :devise_controller?


  # Changes to the importmap will invalidate the etag for HTML responses
  stale_when_importmap_changes

  def after_sign_out_path_for(resource_or_scope)
    new_user_session_path
  end

  private

  def layout_by_resource
    devise_controller? ? "authentication" : "application"
  end

  def require_admin
    redirect_to root_path, alert: "You are not authorized to access this page." unless current_user&.admin?
  end

  protected

  def configure_permitted_parameters
    permitted = [
      :first_name,
      :last_name,
      :username,
      :biography,
      :contribution_philosophy,
      interests: [],
      notification_preferences: {}
    ]

    devise_parameter_sanitizer.permit(:sign_up, keys: permitted)
    devise_parameter_sanitizer.permit(:account_update, keys: permitted)
  end
end
