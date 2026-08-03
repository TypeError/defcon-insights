library(readr)

schedule_url <- "https://info.defcon.org/ht/defcon34/exports/schedule.csv"
schedule_path <- "defcon34/data/dc34_schedule.csv"

dir.create(dirname(schedule_path), recursive = TRUE, showWarnings = FALSE)

read_csv(
  schedule_url,
  col_types = cols(.default = col_character()),
  na = character(),
  show_col_types = FALSE
) |>
  write_csv(schedule_path, na = "")
