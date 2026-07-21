module ApplicationHelper
  def icon(icon_name, options = {})
    custom_icons = {
      "trophy" => "shared/icons/trophy"
    }

    if custom_icons.key?(icon_name)
      render custom_icons[icon_name], class: options
    else
      heroicon icon_name, variant: :outline, options: options
    end
  end
end
