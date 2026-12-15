require 'rails_helper'

RSpec.describe "Devlogs", type: :request do
  describe "POST /devlogs" do
    it "redirects to home when not logged in" do
      post devlogs_path
      expect(response).to redirect_to(home_path)
    end
  end

  describe "PATCH /devlogs/:id" do
    it "redirects to home when not logged in" do
      patch devlog_path(1)
      expect(response).to redirect_to(home_path)
    end
  end

  describe "DELETE /devlogs/:id" do
    it "redirects to home when not logged in" do
      delete devlog_path(1)
      expect(response).to redirect_to(home_path)
    end
  end
end
