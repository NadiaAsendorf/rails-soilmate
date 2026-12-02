require "rails_helper"

RSpec.describe UiHelper, type: :helper do
  describe "#sm_icon" do
    it "renders a decorative inline svg" do
      html = helper.sm_icon(:bell)
      expect(html).to include("<svg", 'aria-hidden="true"', 'stroke="currentColor"')
    end

    it "is labelled when given a label" do
      expect(helper.sm_icon(:bell, label: "Notifications")).to include('role="img"', 'aria-label="Notifications"')
    end

    it "has an upload icon (used by the photo upload area)" do
      expect(helper.sm_icon(:upload)).to include("<svg")
    end

    it "raises a helpful error for unknown icons" do
      expect { helper.sm_icon(:nope) }.to raise_error(ArgumentError, /UiHelper::ICONS/)
    end
  end

  describe "#sm_pill" do
    it "adds variant and size modifiers" do
      expect(helper.sm_pill("Important", variant: :warn,
                                         size: :md)).to include('class="sm-pill sm-pill--warn sm-pill--md"',
                                                                "Important")
    end
  end

  describe "#sm_progress" do
    it "clamps the value and sets ARIA attributes" do
      html = helper.sm_progress(140, label: "Progress")
      expect(html).to include('aria-valuenow="100"', "width: 100%", 'aria-label="Progress"')
    end
  end

  describe "#sm_avatar" do
    it "shows the first letter of the name" do
      expect(helper.sm_avatar("elena")).to include(">E<", 'aria-label="elena profile"')
    end

    it "falls back when there is no name" do
      expect(helper.sm_avatar(nil)).to include(">?<")
    end
  end
end
