# frozen_string_literal: true

RSpec.describe "Scroll to top button" do
  fab!(:topic)
  fab!(:posts) { Fabricate.times(12, :post, topic:, raw: "A long reply for scrolling.\n\n" * 12) }

  let!(:theme) { upload_theme_component }

  def update_settings(values)
    values.each { |name, value| theme.update_setting(name, value) }
    theme.save!
  end

  def button_rect
    page.evaluate_script(<<~JS)
      (() => {
        const rect = document.querySelector(".move-up button").getBoundingClientRect();
        return {
          left: Math.round(rect.left),
          right: Math.round(document.documentElement.clientWidth - rect.right),
          bottom: Math.round(window.innerHeight - rect.bottom),
        };
      })()
    JS
  end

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

  describe "position settings" do
    fab!(:user)

    it "sits in the bottom right corner by default" do
      visit("/t/#{topic.slug}/#{topic.id}")
      expect(page).to have_css("#post_1")

      expect(button_rect).to include("right" => 30, "bottom" => 20)
    end

    it "uses the offsets" do
      update_settings(side_offset: 80, bottom_offset: 120)
      visit("/t/#{topic.slug}/#{topic.id}")
      expect(page).to have_css("#post_1")

      expect(button_rect).to include("right" => 80, "bottom" => 120)
    end

    it "stays clear of the sidebar when moved to the left" do
      SiteSetting.navigation_menu = "sidebar"
      update_settings(position: "left", side_offset: 5)
      sign_in(user)

      [1000, 1400, 2200].each do |width|
        resize_window(width: width) do
          visit("/t/#{topic.slug}/#{topic.id}")
          expect(page).to have_css("#d-sidebar")

          sidebar_right =
            page.evaluate_script(
              "document.querySelector('#d-sidebar').getBoundingClientRect().right",
            )
          expect(button_rect["left"]).to be_within(3).of(sidebar_right + 5)
        end
      end
    end

    it "sits in the bottom left corner when the sidebar is closed" do
      SiteSetting.navigation_menu = "sidebar"
      update_settings(position: "left")
      sign_in(user)
      visit("/t/#{topic.slug}/#{topic.id}")
      expect(page).to have_css("#d-sidebar")
      find(".btn-sidebar-toggle").click
      expect(page).to have_no_css("#d-sidebar")

      expect(button_rect).to include("left" => 30, "bottom" => 20)
    end

    it "sits in the bottom left corner on mobile", mobile: true do
      update_settings(position: "left")
      visit("/t/#{topic.slug}/#{topic.id}")
      expect(page).to have_css("#post_1")

      expect(button_rect).to include("left" => 30, "bottom" => 50)
    end
  end

  describe "show_on setting" do
    fab!(:tag)
    fab!(:tagged_topic) { Fabricate(:topic, tags: [tag]) }

    def expect_button(path, content, shown:)
      visit(path)
      expect(page).to have_css(content)
      expect(page).to have_css(".move-up", visible: :all, count: shown ? 1 : 0)
    end

    it "shows only in topics" do
      update_settings(show_on: "topics")

      expect_button("/t/#{topic.slug}/#{topic.id}", "#post_1", shown: true)
      expect_button("/latest", ".topic-list", shown: false)
    end

    it "shows only on topic lists" do
      update_settings(show_on: "topic lists")

      expect_button("/latest", ".topic-list", shown: true)
      expect_button("/c/#{topic.category.slug}/#{topic.category.id}", ".topic-list", shown: true)
      expect_button("/tag/#{tag.slug}/#{tag.id}", ".topic-list", shown: true)
      expect_button("/t/#{topic.slug}/#{topic.id}", "#post_1", shown: false)
    end

    it "updates when moving between pages" do
      update_settings(show_on: "topic lists")
      visit("/latest")
      expect(page).to have_css(".move-up", visible: :all)

      find(".topic-list a.title[data-topic-id='#{topic.id}']").click
      expect(page).to have_css("#post_1")
      expect(page).to have_no_css(".move-up", visible: :all)
    end
  end
end
