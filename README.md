# DEF CON Insights

Data-driven views of DEF CON schedules, communities, and conference activity.

The [published Quarto site](https://derailable.com/defcon-insights/) currently
includes a DEF CON 34 schedule analysis and supporting tables. It covers session
volume, concurrency, speakers, organizations, tags, locations, and duration.

## Run locally

Requirements: [Quarto](https://quarto.org/), R, and Python 3.11+.

```bash
Rscript -e 'renv::restore()'
uv sync
quarto preview
```

`quarto preview` and `quarto render` run the configured pre-render script, which
refreshes `defcon34/data/dc34_schedule.csv` from the DEF CON 34 schedule export.
An internet connection is therefore required.

## Project layout

```text
defcon34/
├── R/              # Fetching and data preparation
├── data/           # Schedule data
├── index.qmd       # Main analysis
└── table.qmd       # Supporting tables
index.qmd           # Site home page
_quarto.yml         # Site and render configuration
```

The report uses R/tidyverse for analysis and visualization, plus Polars and
Great Tables for the tabular views. GitHub Actions publishes the rendered site
to GitHub Pages through the manually triggered `Publish Quarto site` workflow.

## License

MIT. See [LICENSE](LICENSE).
