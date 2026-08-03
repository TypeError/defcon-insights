library(tidyverse)
library(lubridate)

conference_tz <- "America/Los_Angeles"
max_content_hours <- 4

dc34_schedule <- read_csv(
  "defcon34/data/dc34_schedule.csv",
  col_types = cols(
    start_utc = col_character(),
    end_utc = col_character(),
    .default = col_guess()
  ),
  show_col_types = FALSE
) |>
  select(-any_of("description_snippet")) |>
  mutate(
    schedule_row_id = row_number(),
    start_utc = ymd_hms(start_utc, quiet = TRUE),
    end_utc = ymd_hms(end_utc, quiet = TRUE),
    start_pt = with_tz(start_utc, conference_tz),
    end_pt = with_tz(end_utc, conference_tz),
    duration_minutes_raw = as.numeric(
      difftime(end_utc, start_utc, units = "mins")
    ),
    duration_valid = duration_minutes_raw > 0 &
      duration_minutes_raw <= max_content_hours * 60,
    duration_minutes = if_else(
      duration_valid,
      duration_minutes_raw,
      NA_real_
    ),
    duration_hours = duration_minutes / 60,
    conference_date = as_date(start_pt),
    conference_day = wday(
      start_pt,
      label = TRUE,
      abbr = FALSE,
      week_start = 1
    ),
    start_hour = hour(start_pt) + minute(start_pt) / 60
  )

split_schedule_field <- function(column, output_name) {
  dc34_schedule |>
    select(schedule_row_id, {{ column }}) |>
    separate_longer_delim({{ column }}, delim = ";") |>
    transmute(
      schedule_row_id,
      "{output_name}" := str_squish({{ column }})
    ) |>
    filter(!is.na(.data[[output_name]]), .data[[output_name]] != "") |>
    distinct()
}

dc34_speakers <- split_schedule_field(speaker_names, "speaker_name")
dc34_organizations <- split_schedule_field(
  organization_names,
  "organization_name"
)
dc34_tags <- split_schedule_field(tag_names, "tag_name")

duration_review <- dc34_schedule |>
  filter(is.na(duration_valid) | !duration_valid)
