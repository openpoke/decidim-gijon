# frozen_string_literal: true

require "rails_helper"

describe "Homepage" do
  let!(:organization) { create(:organization) }

  before do
    switch_to_host(organization.host)
    visit decidim.root_path
  end

  it "has a custom footer" do
    expect(page).to have_css("img[alt='Financiado por Red.es y los Fondos de desarrollo regional de EU']")
    within ".all-logos-footer" do
      expect(page).to have_css("img[alt='Decidim Logo']")
      expect(page).to have_css("img[alt='PokeCode.net']")
    end
  end
end
