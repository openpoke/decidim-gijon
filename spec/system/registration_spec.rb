# frozen_string_literal: true

require "rails_helper"

describe "Registration" do
  let(:organization) { create(:organization) }
  let!(:admin) { create(:user, :confirmed, :admin, organization:) }
  let(:last_user) { Decidim::User.last }
  let(:last_group) { Decidim::UserGroup.last }

  before do
    switch_to_host(organization.host)
    visit decidim.new_user_registration_path
  end

  it "Registers a single user" do
    fill_in :registration_user_name, with: "John Doe Mathews"
    fill_in :registration_user_email, with: "john@example.org"
    fill_in :registration_user_password, with: "decidim123456789"
    check :registration_user_tos_agreement
    check :registration_user_newsletter
    click_on "Sign up"

    expect(page).to have_content("A message with a confirmation link has been sent to your email address. Please follow the link to activate your account.")
    expect(last_user.name).to eq("John Doe Mathews")
    expect(last_user.extended_data["name"]).to eq("John")
    expect(last_user.extended_data["surnames"]).to eq("Doe Mathews")
    expect(last_user.extended_data["dni"]).to be_blank
    expect(last_user.extended_data["gender"]).to be_blank
    expect(last_user.extended_data["birthdate"]).to be_blank
  end

  it "Registers a single user with extra data" do
    fill_in :registration_user_name, with: "John Doe"
    fill_in :registration_user_email, with: "john@example.org"
    fill_in :registration_user_password, with: "decidim123456789"
    fill_in :registration_user_dni, with: "123 456 78 a"
    fill_in :registration_user_birthdate, with: Date.new(2000, 2, 1)
    fill_in :registration_user_single_name, with: "John"
    fill_in :registration_user_single_surnames, with: "Doe"
    select "Other", from: :registration_user_gender

    check :registration_user_represent_a_group
    fill_in :registration_user_group_name, with: "My Group"
    fill_in :registration_user_group_email, with: "group@example.org"
    fill_in :registration_user_group_about, with: "About my group"
    fill_in :registration_user_group_document_number, with: "123456789"
    fill_in :registration_user_group_phone, with: "123456789"

    check :registration_user_tos_agreement
    check :registration_user_newsletter

    perform_enqueued_jobs do
      click_on "Sign up"
    end

    expect(page).to have_content("A message with a confirmation link has been sent to your email address. Please follow the link to activate your account.")
    expect(last_user.name).to eq("John Doe")
    expect(last_user.extended_data["dni"]).to eq("12345678A")
    expect(last_user.extended_data["birthdate"]).to eq("2000-02-01")
    expect(last_user.extended_data["name"]).to eq("John")
    expect(last_user.extended_data["surnames"]).to eq("Doe")
    expect(last_user.extended_data["gender"]).to eq("O")

    expect(last_group.name).to eq("My Group")
    expect(last_group.managers.first).to eq(last_user)

    expect(emails.count).to eq(3)
    expect(emails.map { |e| e.subject.to_s }).to include("Confirmation instructions", "Confirmation instructions", "A new user group has been created")
    expect(emails.map { |e| e.to.first.to_s }).to include("john@example.org", "group@example.org", admin.email)
  end

  context "when incorrect group data is provided" do
    it "does not register the user" do
      fill_in :registration_user_name, with: "John Doe"
      fill_in :registration_user_email, with: "john@example.org"
      fill_in :registration_user_password, with: "decidim123456789"

      fill_in :registration_user_dni, with: "123 456 78"

      check :registration_user_represent_a_group
      fill_in :registration_user_group_name, with: "My Group"
      fill_in :registration_user_group_email, with: "incorrect"
      fill_in :registration_user_group_about, with: "About my group"
      fill_in :registration_user_group_document_number, with: "123456789"
      fill_in :registration_user_group_phone, with: "123456789"

      check :registration_user_tos_agreement
      check :registration_user_newsletter

      click_on "Sign up"

      within "[for=registration_user_dni]" do
        expect(page).to have_content("There is an error in this field")
      end
      fill_in :registration_user_dni, with: "12345678a"

      click_on "Sign up"

      expect(page).to have_content("There was a problem creating your account.")
      expect(find("input[type=checkbox][name='user[represent_a_group]']")).to be_checked
      expect(page).to have_css(".form-error.is-visible", text: "is invalid")
      fill_in :registration_user_group_email, with: "group@example.org"
      fill_in :registration_user_password, with: "decidim123456789"

      perform_enqueued_jobs do
        click_on "Sign up"
      end

      expect(page).to have_content("A message with a confirmation link has been sent to your email address. Please follow the link to activate your account.")
      expect(last_user.name).to eq("John Doe")
      expect(last_user.extended_data["dni"]).to eq("12345678A")
    end
  end
end
