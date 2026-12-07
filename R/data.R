#' ATP tour-level singles matches, 2023-2025
#'
#' Match results for men's professional tennis at the ATP tour level from
#' the 2023, 2024, and 2025 seasons. Each row is one completed or partially
#' completed singles match. The data is cleaned and ordered so it can be
#' passed directly to the package's Elo rating functions.
#'
#' The data covers Grand Slams, ATP Masters 1000 events, other ATP tour
#' events, the ATP Finals, and the 2024 Paris Olympics. Davis Cup ties,
#' the Next Gen ATP Finals (which use experimental scoring), and walkovers
#' (where no match was played) are excluded. Retirements and defaults are
#' kept and flagged in `incomplete`.
#'
#' Rows are sorted by tournament date, tournament, round, and match number.
#' Because every match in a tournament shares the same `tourney_date`, this
#' ordering is what lets rating updates run in the order matches were
#' played.
#'
#' @format A data frame with 8,168 rows and 16 variables:
#' \describe{
#'   \item{tourney_id}{Character. Unique tournament identifier. The first
#'     four characters are the season year, for example `"2024-540"` (Wimbledon 2024).}
#'   \item{tourney_name}{Character. Tournament name, for example
#'     `"Wimbledon"`.}
#'   \item{tourney_date}{Date. Tournament start date, usually the Monday of
#'     the tournament week.}
#'   \item{tourney_level}{Character. Tournament tier: `"G"` Grand Slam,
#'     `"M"` Masters 1000, `"A"` other ATP tour event, `"F"` ATP Finals,
#'     `"O"` Olympics.}
#'   \item{surface}{Character. Court surface: `"Hard"`, `"Clay"`, or
#'     `"Grass"`.}
#'   \item{round}{Ordered factor. Round of the tournament, from `"RR"`
#'     (round robin) and `"R128"` through `"F"` (final). `"BR"` is the
#'     Olympic bronze medal match.}
#'   \item{best_of}{Integer. Maximum number of sets: 3 or 5.}
#'   \item{match_num}{Integer. Match identifier within the tournament.}
#'   \item{winner_id}{Integer. Player ID of the match winner.}
#'   \item{winner_name}{Character. Full name of the match winner.}
#'   \item{winner_rank}{Integer. Winner's ATP ranking at the start of the
#'     tournament. `NA` if unranked.}
#'   \item{loser_id}{Integer. Player ID of the match loser.}
#'   \item{loser_name}{Character. Full name of the match loser.}
#'   \item{loser_rank}{Integer. Loser's ATP ranking at the start of the
#'     tournament. `NA` if unranked.}
#'   \item{score}{Character. Final score from the winner's perspective, for
#'     example `"6-4 3-6 7-6(5)"`. Ends in `"RET"` or `"DEF"` when the match
#'     was not finished.}
#'   \item{incomplete}{Logical. `TRUE` if the match ended in a retirement or
#'     default rather than being played to completion.}
#' }
#'
#' @source Jeff Sackmann, Tennis Abstract, "tennis_atp: ATP Tennis Rankings,
#'   Results, and Stats," accessed through the archived mirror "Tennis
#'   Datasets - Archive of Jeff Sackmann's Data," Hugging Face,
#'   <https://huggingface.co/datasets/Aneeshers/tennis-sackmann-archive>.
#'   Licensed under Creative Commons Attribution-NonCommercial-ShareAlike
#'   4.0 International (CC BY-NC-SA 4.0). Cleaning steps are documented in
#'   `data-raw/atp_matches.R`.
#'
#' @examples
#' head(atp_matches)
#'
#' # Matches by surface
#' table(atp_matches$surface)
#'
#' # All Wimbledon finals in the data
#' subset(atp_matches, tourney_name == "Wimbledon" & round == "F")
"atp_matches"
