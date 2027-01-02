class Owner::BrandLogosController < Owner::BrandQuestionsController
  self.question_body = Components::Owner::BrandQuestion::Logo
  self.question_view = Views::Owner::BrandLogos::Edit

  private

  def edit_path = edit_owner_brand_logo_path

  def submit_path = owner_brand_logo_path

  def branding_attrs = remove_logo? ? {} : params.require(:branding).permit(:logo, :logo_source, :logo_frame)

  def remove_logo? = ActiveModel::Type::Boolean.new.cast(params.dig(:branding, :remove_logo))
end
