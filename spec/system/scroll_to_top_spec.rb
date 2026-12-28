# frozen_string_literal: true

RSpec.describe "Scroll to top button" do
  fab!(:topic)
  fab!(:posts) { Fabricate.times(12, :post, topic:, raw: "A long reply for scrolling.\n\n" * 12) }

  before { upload_theme_component }

  def scroll_y
    page.evaluate_script("window.scrollY")
  end

  def scroll_down
    page.execute_script("window.scrollTo(0, 1500)")
  end

  shared_examples "a working scroll to top button" do
    it "appears after scrolling down and returns the reader to the top" do
      visit("/t/#{topic.slug}/#{topic.id}")
      expect(page).to have_css("#post_1")
      expect(page).to have_no_css(".move-up button", visible: :visible)

      scroll_down
      find(".move-up button[aria-label='Scroll to top']").click

      try_until_success { expect(scroll_y).to eq(0) }
      expect(page).to have_no_css(".move-up button", visible: :visible)
    end
  end

  include_examples "a working scroll to top button"

  context "when on mobile", mobile: true do
    include_examples "a working scroll to top button"
  end

  it "goes to the first post when a long topic is opened partway down" do
    Fabricate.times(30, :post, topic:, raw: "A long reply for scrolling.\n\n" * 12)

    visit("/t/#{topic.slug}/#{topic.id}/40")
    expect(page).to have_css("#post_40")
    expect(page).to have_no_css("#post_1")

    find(".move-up button").click

    expect(page).to have_css("#post_1")
    try_until_success { expect(scroll_y).to eq(0) }
  end

  it "keeps working after moving to another page" do
    visit("/t/#{topic.slug}/#{topic.id}")
    expect(page).to have_css("#post_1")
    scroll_down
    expect(page).to have_css(".move-up button", visible: :visible)

    find("#site-logo, .title a", match: :first).click
    expect(page).to have_css(".topic-list")
    expect(page).to have_no_css(".move-up button", visible: :visible)
    expect(page).to have_css(".move-up", visible: :all, count: 1)
  end
end
