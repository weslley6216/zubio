class AddPanelColorToBrandings < ActiveRecord::Migration[8.1]
  def change
    add_column :brandings, :panel_color, :string
  end
end
