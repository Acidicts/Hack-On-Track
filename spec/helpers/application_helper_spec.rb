require 'rails_helper'

RSpec.describe ApplicationHelper, type: :helper do
  describe "#format_duration" do
    it "returns 0 secs for zero or negative durations" do
      expect(helper.format_duration(0)).to eq("0 secs")
      expect(helper.format_duration(-10)).to eq("0 secs")
    end

    it "formats seconds, minutes, and hours" do
      expect(helper.format_duration(1)).to eq("1 sec")
      expect(helper.format_duration(59)).to eq("59 secs")
      expect(helper.format_duration(60)).to eq("1 min")
      expect(helper.format_duration(61)).to eq("1 min 1 sec")
      expect(helper.format_duration(3600)).to eq("1 hr")
    end

    it "combines units and pluralizes" do
      expect(helper.format_duration(3661)).to eq("1 hr 1 min 1 sec")
      expect(helper.format_duration(7322)).to eq("2 hrs 2 mins 2 secs")
    end
  end
end
