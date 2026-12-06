# Millstone

| Directory  | Contents                           |
| ---------- | ---------------------------------- |
| `website/` | Restaurant website, built with Hugo |
| `brand-assets/` | Logos and photos saved from the previous millstonesocial.com site |

## Run the website locally

```sh
hugo server --source website
```

Then open <http://localhost:1313/>.

## Build for publishing

Set `--baseURL` to the address where the site will be served, including any
subfolder, with a trailing slash:

```sh
hugo --source website --minify --cleanDestinationDir \
  --destination dist --baseURL https://www.example.com/restaurant/
```

Upload the contents of `website/dist/` to the matching folder on the web server.
Don't upload `website/public/`: `hugo server` writes development files there.

## Private preview

The preview is published to a hidden folder on another website. From that
website's directory (the one with its `Makefile`), run:

```sh
make millstonepublish
```

The folder name and address are set in that `Makefile`.

## Where to edit

| To change                        | Edit                                  |
| -------------------------------- | ------------------------------------- |
| Name, address, phone, email      | `website/hugo.toml`                   |
| Splash headline and photos       | `website/layouts/home.html`           |
| Home page welcome text           | `website/content/_index.md`           |
| Menu page introduction           | `website/content/menu/_index.md`      |
| Menu sections, items, and prices | `website/data/menu.json`              |
| Hours                            | `website/data/hours.json`             |
| Colors and fonts                 | top of `website/assets/css/main.css`  |
| Page structure                   | `website/layouts/`                    |

## Data files

Both files follow Toast's API formats. The values in them are placeholders.

- `menu.json`: response of `GET /menus/v2/menus`
  ([Toast menus API](https://doc.toasttab.com/openapi/menus/overview/))
- `hours.json`: the `schedules` object from
  `GET /restaurants/v1/restaurants/{restaurantGUID}`
  ([Toast restaurants API](https://doc.toasttab.com/openapi/restaurants/operation/restaurantsRestaurantGuidGet/))

## Reopening mode

While `params.reopening.active` is `true` in `website/hugo.toml`, the site shows
the reopening banner, and hides the menu and hours until `showMenu` and
`showHours` are set to `true`. The JSON data files still hold placeholders, so
replace them before turning those on.
