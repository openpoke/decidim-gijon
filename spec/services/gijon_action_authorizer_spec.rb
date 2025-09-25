# frozen_string_literal: true

require "rails_helper"

describe GijonActionAuthorizer do
  subject { authorizer }

  let(:organization) { create(:organization, available_authorizations: [name]) }
  let(:name) { "gijon_authorization_handler" }
  let(:user) { create(:user, organization:) }
  let(:authorizer) { described_class.new(authorization, options, nil, nil) }
  let(:response) { subject.authorize }

  let!(:authorization) do
    create(:authorization, :granted, name:, metadata:, user:)
  end

  let(:metadata) do
    {
      date_of_birth:,
      document_number:
    }
  end

  let(:document_number) { "57625698" }
  let(:date_of_birth) { 18.years.ago.to_date }
  let(:options) { { "age" => age_option } }
  let(:age_option) { "any" }

  describe "#authorize" do
    context "when authorization is missing" do
      let(:authorization) { nil }

      it "returns missing status" do
        expect(response).to eq([:missing, { action: :authorize }])
      end
    end

    context "when age option is any" do
      let(:age_option) { "any" }

      it "returns ok status" do
        expect(response).to eq([:ok, {}])
      end
    end

    context "when age option is over_16" do
      let(:age_option) { "over_16" }

      context "when user is over 16" do
        let(:date_of_birth) { 17.years.ago.to_date }

        it "returns ok status" do
          expect(response).to eq([:ok, {}])
        end
      end

      context "when user is exactly 16" do
        let(:date_of_birth) { 16.years.ago.to_date }

        it "returns ok status" do
          expect(response).to eq([:ok, {}])
        end
      end

      context "when user is under 16" do
        let(:date_of_birth) { 15.years.ago.to_date }

        it "returns unauthorized status with error message" do
          expect(response).to eq([:unauthorized, { fields: { date_of_birth: I18n.t("decidim.authorization_handlers.gijon_authorization_handler.errors.not_over_16") } }])
        end
      end

      context "when date_of_birth is invalid" do
        let(:date_of_birth) { "invalid-date" }

        it "logs the error and returns ok status" do
          expect(Rails.logger).to receive(:error).with(/AGE CHECK ERROR/)
          expect(response).to eq([:ok, {}])
        end
      end

      context "when date_of_birth is nil" do
        let(:date_of_birth) { nil }

        it "returns unauthorized status with error message" do
          expect(response).to eq([:unauthorized, { fields: { date_of_birth: I18n.t("decidim.authorization_handlers.gijon_authorization_handler.errors.not_over_16") } }])
        end
      end
    end

    context "when age option is over_18" do
      let(:age_option) { "over_18" }

      context "when user is over 18" do
        let(:date_of_birth) { 19.years.ago.to_date }

        it "returns ok status" do
          expect(response).to eq([:ok, {}])
        end
      end

      context "when user is exactly 18" do
        let(:date_of_birth) { 18.years.ago.to_date }

        it "returns ok status" do
          expect(response).to eq([:ok, {}])
        end
      end

      context "when user is under 18" do
        let(:date_of_birth) { 17.years.ago.to_date }

        it "returns unauthorized status with error message" do
          expect(response).to eq([:unauthorized, { fields: { date_of_birth: I18n.t("decidim.authorization_handlers.gijon_authorization_handler.errors.not_over_18") } }])
        end
      end

      context "when date_of_birth is invalid" do
        let(:date_of_birth) { "invalid-date" }

        it "logs the error and returns ok status" do
          expect(Rails.logger).to receive(:error).with(/AGE CHECK ERROR/)
          expect(response).to eq([:ok, {}])
        end
      end

      context "when date_of_birth is nil" do
        let(:date_of_birth) { nil }

        it "returns unauthorized status with error message" do
          expect(response).to eq([:unauthorized, { fields: { date_of_birth: I18n.t("decidim.authorization_handlers.gijon_authorization_handler.errors.not_over_18") } }])
        end
      end
    end
  end
end
