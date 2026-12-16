require "rails_helper"

RSpec.describe "Name article discipline" do
  let(:article_before_interpolation) { /\b(?:a|o|na|no|da|do|pela|pelo)[ \t]+(?:%s|%<[^>]*>s|\#\{)/i }

  it "leaves no article or contraction right before an interpolated name in app" do
    offenders = Dir[Rails.root.join("app/**/*.rb")].select do |path|
      File.readlines(path, chomp: true).grep(article_before_interpolation).any?
    end

    expect(offenders.map { |path| Pathname.new(path).relative_path_from(Rails.root).to_s }).to be_empty
  end

  it "flags an article right before each interpolation form" do
    expect([ "na %s", "A %<professional>s já", 'horário na #{name}' ].grep(article_before_interpolation).size).to eq(3)
  end

  it "keeps a time contraction like 'às %<time>s' out of the count" do
    expect([ "às %<time>s" ].grep(article_before_interpolation)).to be_empty
  end

  it "keeps a plain phrase like 'em dia' out of the count" do
    expect([ "Nada em dia por aqui" ].grep(article_before_interpolation)).to be_empty
  end
end
