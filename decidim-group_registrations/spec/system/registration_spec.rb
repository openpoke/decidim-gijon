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
    fill_in :registration_user_name, with: "John Doe"
    fill_in :registration_user_email, with: "john@example.org"
    fill_in :registration_user_password, with: "decidim123456789"
    check :registration_user_tos_agreement
    check :registration_user_newsletter
    click_on "Sign up"

    expect(page).to have_content("A message with a confirmation link has been sent to your email address. Please follow the link to activate your account.")
    expect(last_user.name).to eq("John Doe")
  end

  it "Registers a single user in a group" do
    fill_in :registration_user_name, with: "John Doe"
    fill_in :registration_user_email, with: "john@example.org"
    fill_in :registration_user_password, with: "decidim123456789"
    check :registration_user_tos_agreement
    check :registration_user_newsletter
    check :registration_user_represent_a_group
    fill_in :registration_user_group_name, with: "My Group"
    fill_in :registration_user_group_email, with: "group@example.org"
    fill_in :registration_user_group_about, with: "About my group"
    fill_in :registration_user_group_document_number, with: "123456789"
    fill_in :registration_user_group_phone, with: "123456789"

    perform_enqueued_jobs do
      click_on "Sign up"
    end

    expect(page).to have_content("A message with a confirmation link has been sent to your email address. Please follow the link to activate your account.")
    expect(last_user.name).to eq("John Doe")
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
      check :registration_user_tos_agreement
      check :registration_user_newsletter
      check :registration_user_represent_a_group
      fill_in :registration_user_group_name, with: "My Group"
      fill_in :registration_user_group_email, with: "incorrect"
      fill_in :registration_user_group_about, with: "About my group"
      fill_in :registration_user_group_document_number, with: "123456789"
      fill_in :registration_user_group_phone, with: "123456789"

      click_on "Sign up"
      expect(find("input[type=checkbox][name='user[represent_a_group]']")).to be_checked
      expect(page).to have_css(".form-error.is-visible", text: "is invalid")
      expect(page).to have_content("There was a problem creating your account.")
    end
  end
end
