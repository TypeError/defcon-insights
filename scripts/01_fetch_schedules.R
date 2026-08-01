library(purrr)
library(readr)
library(dplyr)
library(lubridate)
library(stringr)
library(tidyr)

dc34_schedule <- read_csv(
  "https://info.defcon.org/ht/defcon34/exports/schedule.csv",
  col_types = cols(
    start_utc = col_character(),
    end_utc = col_character()
  )
) |>
  select(!description_snippet) |>
  mutate(
    start_utc = parse_date_time(
      start_utc,
      orders = c("ymd HMS", "ymd"),
      tz = "UTC"
    ),
    end_utc = parse_date_time(
      end_utc,
      orders = c("ymd HMS", "ymd"),
      tz = "UTC"
    ),
    start_pt = with_tz(start_utc, "America/Los_Angeles"),
    end_pt = with_tz(end_utc, "America/Los_Angeles"),
    duration_minutes = as.numeric(
      difftime(end_utc, start_utc, units = "mins")
    )
  )


dc34_speakers <- dc34_schedule |>
  select(speaker_names) |>
  separate_longer_delim(
    speaker_names,
    delim = ";"
  ) |>
  mutate(
    speaker_names = str_trim(speaker_names)
  ) |>
  filter(
    !is.na(speaker_names),
    speaker_names != ""
  )

dc34_tags <- dc34_schedule |>
  select(tag_names) |>
  separate_longer_delim(
    tag_names,
    delim = ";"
  ) |>
  mutate(
    tag_names = str_trim(tag_names)
  ) |>
  filter(
    !is.na(tag_names),
    tag_names != ""
  )

dc34_metrics <- list(
  total_sessions = nrow(dc34_schedule),
  total_content = n_distinct(dc34_schedule$content_id),
  total_hours = sum(dc34_schedule$duration_minutes, na.rm = TRUE) / 60,
  first_event = min(dc34_schedule$start_pt, na.rm = TRUE),
  last_event = max(dc34_schedule$end_pt, na.rm = TRUE),
  speaker_count = n_distinct(dc34_speakers$speaker_names),
  organizations = n_distinct(dc34_schedule$organization_names, na.rm = TRUE),
  locations = n_distinct(dc34_schedule$location_name, na.rm = TRUE),
  tags = n_distinct(dc34_tags$tag_names, na.rm = TRUE)
)
