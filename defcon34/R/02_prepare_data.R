library(tidyverse)
library(lubridate)

conference_tz <- "America/Los_Angeles"
conference_start_date <- as_date("2026-08-06")
conference_end_date <- as_date("2026-08-09")
max_session_hours <- 4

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
    session_duration_valid = !is.na(start_pt) &
      !is.na(end_pt) &
      end_pt > start_pt &
      !is.na(duration_minutes_raw) &
      duration_minutes_raw > 0 &
      duration_minutes_raw <= max_session_hours * 60,
    duration_minutes = if_else(
      session_duration_valid,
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

report_schedule <- dc34_schedule |>
  filter(
    between(
      conference_date,
      conference_start_date,
      conference_end_date
    )
  )

duration_schedule <- report_schedule |>
  filter(session_duration_valid)

split_schedule_field <- function(data, column, output_name) {
  data |>
    select(schedule_row_id, {{ column }}) |>
    separate_longer_delim({{ column }}, delim = ";") |>
    transmute(
      schedule_row_id,
      "{output_name}" := str_squish({{ column }})
    ) |>
    filter(!is.na(.data[[output_name]]), .data[[output_name]] != "") |>
    distinct()
}

dc34_speakers <- split_schedule_field(
  report_schedule,
  speaker_names,
  "speaker_name"
)
dc34_organizations <- split_schedule_field(
  report_schedule,
  organization_names,
  "organization_name"
)
dc34_tags <- split_schedule_field(
  report_schedule,
  tag_names,
  "tag_name"
)

duration_review <- report_schedule |>
  filter(is.na(session_duration_valid) | !session_duration_valid)
