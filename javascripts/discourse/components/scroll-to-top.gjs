import Component from "@glimmer/component";
import { tracked } from "@glimmer/tracking";
import { inject as controller } from "@ember/controller";
import { on } from "@ember/modifier";
import { action } from "@ember/object";
import { service } from "@ember/service";
import { eq } from "discourse/truth-helpers";
import dConcatClass from "discourse/ui-kit/helpers/d-concat-class";
import dIcon from "discourse/ui-kit/helpers/d-icon";
import { i18n } from "discourse-i18n";

const SHOW_AFTER_PX = 100;
const TOPIC_ROUTES = /^topic\./;
const TOPIC_LIST_ROUTES = /^(discovery\.|tag\.|tags\.(show|untagged))/;

export default class ScrollToTop extends Component {
  @service router;
  @controller("topic") topicController;

  @tracked isVisible = window.scrollY > SHOW_AFTER_PX;

  constructor() {
    super(...arguments);
    window.addEventListener("scroll", this.updateVisibility, { passive: true });
  }

  willDestroy() {
    super.willDestroy(...arguments);
    window.removeEventListener("scroll", this.updateVisibility);
  }

  get isOnTopic() {
    return TOPIC_ROUTES.test(this.router.currentRouteName);
  }

  get shouldRender() {
    switch (settings.show_on) {
      case "topics":
        return this.isOnTopic;
      case "topic lists":
        return TOPIC_LIST_ROUTES.test(this.router.currentRouteName);
      default:
        return true;
    }
  }

  // Opening a topic partway down only loads the posts around that point.
  // Scrolling up from there loads earlier posts and never reaches the first one.
  get hasUnloadedPostsAbove() {
    return (
      this.isOnTopic && this.topicController.model?.postStream?.canPrependMore
    );
  }

  @action
  updateVisibility() {
    const isVisible = window.scrollY > SHOW_AFTER_PX;

    if (isVisible !== this.isVisible) {
      this.isVisible = isVisible;
    }
  }

  @action
  scrollToTop() {
    if (this.hasUnloadedPostsAbove) {
      this.topicController.jumpTop();
      return;
    }

    const reduceMotion = window.matchMedia(
      "(prefers-reduced-motion: reduce)"
    ).matches;

    window.scrollTo({ top: 0, behavior: reduceMotion ? "auto" : "smooth" });
  }

  <template>
    {{#if this.shouldRender}}
      <div
        class={{dConcatClass
          "move-up"
          (if (eq settings.position "left") "is-left")
          (if this.isVisible "is-visible")
        }}
      >
        <button
          aria-label={{i18n (themePrefix "scroll_to_top")}}
          title={{i18n (themePrefix "scroll_to_top")}}
          type="button"
          {{on "click" this.scrollToTop}}
        >
          {{dIcon "chevron-up"}}
        </button>
      </div>
    {{/if}}
  </template>
}
