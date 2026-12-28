# Scroll to Top

A Discourse theme component. It adds a button in the corner of the page that takes readers back to the top of the page. The button shows up once you've scrolled down a little.

In a long topic that was opened partway down, the button goes to the first post.

## Requirements

Discourse 2026.7 or newer.

## Install

In your Discourse admin, go to the themes and components page, install from a Git repository, and use this address:

```
https://github.com/davidkingham/Scroll-to-Top
```

Then add the component to your theme.

## Settings

| Setting | Default | What it does |
|---|---|---|
| `position` | right | Puts the button in the bottom right or bottom left corner. On the left it sits beside the sidebar when the sidebar is open. |
| `show_on` | everywhere | Shows the button everywhere, only in topics, or only on topic lists (Latest, Top, categories, tags). |
| `side_offset` | 30 | Distance from the side of the screen, in pixels. |
| `bottom_offset` | 20 | Distance from the bottom of the screen, in pixels. On phones the button sits 30 pixels higher, to stay clear of the topic progress. |

## Styling

The button uses your color scheme's quaternary color, with the secondary color for the arrow. To change it, use the `.move-up` and `.move-up button` classes in your theme's CSS.

## Tests

The tests run on every pull request and every night, against the latest Discourse and the current long-term release (ESR).

## License

GPL-3.0. See [LICENSE](LICENSE).
