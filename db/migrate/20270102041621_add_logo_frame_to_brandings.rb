class AddLogoFrameToBrandings < ActiveRecord::Migration[8.1]
  def change
    add_column :brandings, :logo_frame, :jsonb, null: false, default: {}
  end
end
