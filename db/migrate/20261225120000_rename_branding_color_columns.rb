class RenameBrandingColorColumns < ActiveRecord::Migration[8.1]
  def change
    rename_column :brandings, :brand_600, :accent_hex
    rename_column :brandings, :brand_background, :background_hex
    remove_column :brandings, :brand_secondary_600, :string
  end
end
