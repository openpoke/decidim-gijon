# frozen_string_literal: true

require "rails_helper"

describe "Registration" do
  let(:organization) { create(:organization) }
  let!(:admin) { create(:user, :confirmed, :admin, organization:) }
  let(:user) { create(:user, :confirmed, name: "I don't like my name", organization:) }

  before do
    switch_to_host(organization.host)
    login_as user, scope: :user
    visit decidim.account_path
  end

  it "Updates the user's account" do
    fill_in :user_name, with: "John Doe Mathews"

    click_on "Update account"

    expect(page).to have_content("Your account was successfully updated.")
    expect(user.reload.name).to eq("John Doe Mathews")
    expect(user.extended_data["name"]).to eq("John")
    expect(user.extended_data["surnames"]).to eq("Doe Mathews")
    expect(user.extended_data["dni"]).to be_blank
    expect(user.extended_data["gender"]).to be_blank
    expect(user.extended_data["birthdate"]).to be_blank
    expect(user.extended_data["hidden_profile"]).to be_blank

    visit decidim.profile_path(user.nickname)

    expect(page).to have_content("John Doe Mathews")
    expect(page).to have_no_content("This profile is not public.")
  end

  it "Updates the user's account with extra data" do
    fill_in :user_name, with: "John Doe"
    fill_in :user_dni, with: "123 456 78 a"
    fill_in :user_birthdate, with: Date.new(2000, 2, 1)
    fill_in :user_single_name, with: "John"
    fill_in :user_single_surnames, with: "Doe"
    select "Other", from: :user_gender

    click_on "Update account"

    expect(page).to have_content("Your account was successfully updated.")
    expect(user.reload.name).to eq("John Doe")
    expect(user.extended_data["dni"]).to eq("12345678A")
    expect(user.extended_data["birthdate"]).to eq("2000-02-01")
    expect(user.extended_data["name"]).to eq("John")
    expect(user.extended_data["surnames"]).to eq("Doe")
    expect(user.extended_data["gender"]).to eq("O")
  end

  it "Allows to hide the profile" do
    uncheck :user_public_profile

    click_on "Update account"

    expect(page).to have_content("Your account was successfully updated.")
    expect(user.reload.extended_data["hidden_profile"]).to be_present

    visit decidim.profile_path(user.nickname)

    expect(page).to have_no_content("John Doe")
    expect(page).to have_content("This profile is not public.")
  end
end
