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

avg_steps <- oura_data |>
  summarise(avg_steps = mean(steps, na.rm = TRUE)) |>
  pull(avg_steps)

sleep_hours <- oura_data |>
  select(date, sleep_hours) |>
  slice(-1)

avg_sleep_hours <- sleep_hours |>
  summarise(avg_sleep_hours = mean(sleep_hours, na.rm = TRUE)) |>
  pull(avg_sleep_hours)

bed_time <- oura_data |>
  select(date, bedtime_start, bedtime_end) |>
  slice(-1)

avg_bed_time <- bed_time |>
  summarise(
    avg_bedtime_start = mean(bedtime_start, na.rm = TRUE),
    avg_bedtime_end = mean(bedtime_end, na.rm = TRUE)
  ) |>
  mutate(
    avg_bedtime_start = format(avg_bedtime_start, "%H:%M:%S"),
    avg_bedtime_end = format(avg_bedtime_end, "%H:%M:%S")
  )
