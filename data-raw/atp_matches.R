## code to prepare `atp_matches` dataset goes here
##
## Source: Jeff Sackmann's ATP match files (CC BY-NC-SA 4.0), via the
## archived mirror at https://huggingface.co/datasets/Aneeshers/tennis-sackmann-archive
## Seasons: 2023-2025, tour-level main-draw singles.

library(readr)
library(dplyr)

base_url <- "https://huggingface.co/datasets/Aneeshers/tennis-sackmann-archive/resolve/main/atp/"
years <- 2023:2025

raw <- years |>
  lapply(function(y) {
    read_csv(paste0(base_url, "atp_matches_", y, ".csv"),
             col_types = cols(.default = col_character()))
  }) |>
  bind_rows()

round_levels <- c("RR", "R128", "R64", "R32", "R16", "QF", "SF", "BR", "F")

atp_matches <- raw |>
  # Keep individual tour-level events: Grand Slams (G), Masters (M),
  # other ATP events (A), Tour Finals (F), and the Olympics (O).
  # Davis Cup (D) is a team event and is dropped.
  filter(tourney_level %in% c("G", "M", "A", "F", "O")) |>
  # Next Gen Finals uses experimental scoring rules, so it is excluded.
  filter(!grepl("Next ?Gen", tourney_name)) |>
  # Walkovers: no match was played.
  filter(score != "W/O") |>
  filter(!is.na(surface)) |>
  mutate(
    tourney_date = as.Date(tourney_date, format = "%Y%m%d"),
    round        = factor(round, levels = round_levels, ordered = TRUE),
    best_of      = as.integer(best_of),
    match_num    = as.integer(match_num),
    winner_id    = as.integer(winner_id),
    loser_id     = as.integer(loser_id),
    winner_rank  = as.integer(winner_rank),
    loser_rank   = as.integer(loser_rank),
    # Retirements (RET) and defaults (DEF) were started but not finished.
    incomplete   = grepl("RET|DEF", score)
  ) |>
  # Elo depends on match order. Every match in an event shares one date,
  # so order within each event by round, then match number.
  arrange(tourney_date, tourney_id, round, match_num) |>
  select(tourney_id, tourney_name, tourney_date, tourney_level, surface,
         round, best_of, match_num,
         winner_id, winner_name, winner_rank,
         loser_id, loser_name, loser_rank,
         score, incomplete) |>
  as.data.frame()

usethis::use_data(atp_matches, overwrite = TRUE)
