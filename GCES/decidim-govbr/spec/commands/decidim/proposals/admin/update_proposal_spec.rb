# frozen_string_literal: true

require "rails_helper"

describe Decidim::Proposals::Admin::UpdateProposal do
  let(:form_klass) { Decidim::Proposals::Admin::ProposalForm }

  let(:component) { create(:proposal_component) }
  let(:organization) { component.organization }
  let(:user) { create :user, :admin, :confirmed, organization: organization }
  let(:form) do
    form_klass.from_params(
      form_params
    ).with_context(
      current_organization: organization,
      current_participatory_space: component.participatory_space,
      current_user: user,
      current_component: component
    )
  end

  let!(:proposal) do
    create(
      :proposal,
      :official,
      component: component,
      participatory_text_level: participatory_text_level
    )
  end

  let(:has_address) { false }
  let(:address) { nil }
  let(:attachment_params) { [] }
  let(:uploaded_photos) { [] }
  let(:current_photos) { [] }
  let(:latitude) { 40.1234 }
  let(:longitude) { 2.1234 }
  let(:is_interactive) { false }
  let(:participatory_text_level) { "article" }
  let(:image_attachment) { nil }

  describe "call" do
    let(:form_params) do
      {
        title: { en: "A reasonable proposal title" },
        body: { en: "A reasonable proposal body" },
        address: address,
        has_address: has_address,
        attachment: attachment_params,
        photos: current_photos,
        add_photos: uploaded_photos,
        is_interactive: is_interactive,
        participatory_text_level: participatory_text_level,
        image_attachment: image_attachment
      }
    end

    let(:command) do
      described_class.new(form, proposal)
    end

    describe "when the form is not valid" do
      before do
        allow(form).to receive(:invalid?).and_return(true)
      end

      it "broadcasts invalid" do
        expect { command.call }.to broadcast(:invalid)
      end

      it "doesn't update the proposal" do
        expect do
          command.call
        end.not_to change(proposal, :title)
      end
    end

    describe "when the form is valid" do
      it "broadcasts ok" do
        expect { command.call }.to broadcast(:ok)
      end

      it "updates the proposal" do
        locale = I18n.locale.to_s
        expect do
          command.call
        end.to change { [proposal.title[locale], proposal.is_interactive] }.to(
          ["A reasonable proposal title", false]
        )
      end

      it "traces the update", versioning: true do
        expect(Decidim.traceability)
          .to receive(:update!)
          .with(proposal, user, a_kind_of(Hash))
          .and_call_original

        expect { command.call }.to change(Decidim::ActionLog, :count)

        action_log = Decidim::ActionLog.last
        expect(action_log.version).to be_present
        expect(action_log.version.event).to eq "update"
      end

      context "when attachments are allowed" do
        let(:component) { create(:proposal_component, :with_attachments_allowed) }

        let(:uploaded_photos) do
          [
            {
              file: upload_test_file(Decidim::Dev.asset("city.jpeg"), content_type: "image/jpeg")
            }
          ]
        end

        it "creates an atachment for the proposal" do
          expect { command.call }.to change(Decidim::Attachment, :count).by(1)
          last_proposal = Decidim::Proposals::Proposal.last
          last_attachment = Decidim::Attachment.last
          expect(last_attachment.attached_to).to eq(last_proposal)
        end

        context "when attachment is left blank" do
          let(:attachment_params) do
            {
              title: ""
            }
          end

          it "broadcasts ok" do
            expect { command.call }.to broadcast(:ok)
          end
        end
      end

      it_behaves_like "admin manages resource gallery" do
        let(:component) { create(:proposal_component, :with_attachments_allowed) }
        let!(:resource) { proposal }
        let(:command) { described_class.new(form, resource) }
        let(:resource_class) { Decidim::Proposals::Proposal }
        let(:attachment_params) { { title: "" } }
      end
    end

    describe "updates participatory text" do
      let(:image_blob) do
        ActiveStorage::Blob.create_and_upload!(
          io: File.open(Decidim::Dev.test_file("city.jpeg", "image/jpeg"), "rb"),
          filename: "city.jpeg",
          content_type: "image/jpeg"
        )
      end

      let(:image_attachment) do
        {
          "0" => { file: image_blob.signed_id }
        }
      end

      context "when type image" do
        let(:participatory_text_level) { "image" }

        context "when user sends a valid image" do
          it "updates successfully" do
            expect { command.call }.to broadcast(:ok).and change(Decidim::Attachment, :count).by(1)

            last_attachment = Decidim::Attachment.last
            proposal.reload

            expect(proposal.image_attachment).to eq(last_attachment)
            expect(proposal.image?).to be(true)
          end
        end

        context "when user sends an invalid image" do
          let(:image_blob) do
            ActiveStorage::Blob.create_and_upload!(
              io: File.open("app/lib/decidim/dev/assets/roadmap_2024.png", "rb"),
              filename: "roadmap_2024.png",
              content_type: "image/png"
            )
          end

          let(:image_attachment) do
            {
              "0" => { file: image_blob.signed_id }
            }
          end

          it "doesn't update and raise validation error" do
            expect { command.call }.to raise_error(
              an_instance_of(ActiveRecord::RecordInvalid).and(
                having_attributes(message: "Validation failed: File File resolution is too large")
              )
            )
          end
        end
      end

      context "when type article" do
        let(:participatory_text_level) { "article" }

        context "when user sends a valid image" do
          it "updates successfully" do
            expect { command.call }.to broadcast(:ok).and change(Decidim::Attachment, :count).by(1)

            last_attachment = Decidim::Attachment.last
            proposal.reload

            expect(proposal.image_attachment).to eq(last_attachment)
            expect(proposal.article?).to be(true)
          end
        end

        context "when user sends an invalid image" do
          let(:image_blob) do
            ActiveStorage::Blob.create_and_upload!(
              io: File.open("app/lib/decidim/dev/assets/roadmap_2024.png", "rb"),
              filename: "roadmap_2024.png",
              content_type: "image/png"
            )
          end

          let(:image_attachment) do
            {
              "0" => { file: image_blob.signed_id }
            }
          end

          it "doesn't update and raise validation error" do
            expect { command.call }.to raise_error(
              an_instance_of(ActiveRecord::RecordInvalid).and(
                having_attributes(message: "Validation failed: File File resolution is too large")
              )
            )
          end
        end
      end
    end
  end
end
