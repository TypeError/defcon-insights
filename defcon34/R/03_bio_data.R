library(tidyverse)
library(janitor)

oura_data <- read_csv("defcon34/data/oura_2026-08-06_2026-08-09_trends.csv") |>
  clean_names() |>
  select(
    date,
    steps,
    equivalent_walking_distance,
    activity_burn,
    total_sleep_duration,
    bedtime_start,
    bedtime_end
  ) |>
  mutate(
    equivalent_walking_distance_miles = equivalent_walking_distance / 1609.344,
    sleep_hours = total_sleep_duration / 3600,
    bedtime_start = ymd_hms(bedtime_start) |>
      with_tz(tzone = "America/Los_Angeles"),
    bedtime_end = ymd_hms(bedtime_end) |>
      with_tz(tzone = "America/Los_Angeles")
  )

activity_avgs <- oura_data |>
  summarise(
    avg_steps = mean(steps, na.rm = TRUE),
    avg_equivalent_walking_miles = mean(
      equivalent_walking_distance_miles,
      na.rm = TRUE
    ),
    avg_activity_burn = mean(activity_burn, na.rm = TRUE)
  )

sleep_avgs <- oura_data |>
  slice(-1) |>
  summarise(
    avg_sleep_hours = mean(sleep_hours, na.rm = TRUE),
    avg_bedtime_start = mean(bedtime_start, na.rm = TRUE),
    avg_bedtime_end = mean(bedtime_end, na.rm = TRUE)
  )
