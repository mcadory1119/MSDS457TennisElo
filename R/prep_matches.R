#' Prepare match results for Elo ratings
#'
#' Cleans a table of match results into the format [compute_elo()] expects:
#' one row per match, valid surfaces only, real dates, and rows in the order
#' the matches were played. Use it when you bring your own match data, such
#' as additional seasons from Jeff Sackmann's ATP files. The bundled
#' [atp_matches] dataset has already been prepared this way.
#'
#' Elo ratings depend on the order of results, but every match in a
#' tournament shares the same `tourney_date`. When the data has `round` and
#' `match_num` columns, matches within each tournament are ordered by round
#' (round robin first, then the first round through the final) and then by
#' match number.
#'
#' @param matches A data frame of match results with at least the columns
#'   `tourney_date`, `surface`, `winner_name`, and `loser_name`.
#'   `tourney_date` can be a `Date`, a `"YYYY-MM-DD"` string, or a
#'   `YYYYMMDD` number as in Sackmann's raw files.
#' @param surfaces Character vector of surfaces to keep. Defaults to
#'   `c("Hard", "Clay", "Grass")`; rows on other surfaces (such as carpet)
#'   or with a missing surface are dropped.
#' @param drop_walkovers Logical. If `TRUE` (the default) and the data has a
#'   `score` column, matches recorded as walkovers (`"W/O"`) are removed,
#'   since no tennis was played.
#' @param drop_incomplete Logical. If `TRUE` and the data has a `score`
#'   column, retirements (`"RET"`) and defaults (`"DEF"`) are also removed.
#'   Defaults to `FALSE`.
#'
#' @return A data frame with the same columns as `matches`, filtered and
#'   sorted, with `tourney_date` converted to `Date` and row names reset.
#' @seealso [compute_elo()] to rate the prepared matches.
#' @export
#'
#' @examples
#' raw <- data.frame(
#'   tourney_id   = "2025-001",
#'   tourney_date = 20250106,
#'   surface      = c("Hard", "Hard", "Carpet"),
#'   round        = c("F", "SF", "SF"),
#'   match_num    = c(3, 1, 2),
#'   winner_name  = c("Player A", "Player A", "Player C"),
#'   loser_name   = c("Player B", "Player D", "Player B"),
#'   score        = c("6-4 6-4", "W/O", "6-3 6-3")
#' )
#' prep_matches(raw)
#'
#' # Keep only clay-court matches from the bundled data
#' clay <- prep_matches(atp_matches, surfaces = "Clay")
#' nrow(clay)
prep_matches <- function(matches,
                         surfaces = c("Hard", "Clay", "Grass"),
                         drop_walkovers = TRUE,
                         drop_incomplete = FALSE) {
  check_columns(matches,
                c("tourney_date", "surface", "winner_name", "loser_name"))
  if (!is.character(surfaces) || length(surfaces) == 0) {
    stop("`surfaces` must be a character vector, e.g. c(\"Hard\", \"Clay\").",
         call. = FALSE)
  }
  surfaces <- vapply(surfaces, check_surface, character(1), USE.NAMES = FALSE)
  if (!is.logical(drop_walkovers) || length(drop_walkovers) != 1 ||
      is.na(drop_walkovers)) {
    stop("`drop_walkovers` must be TRUE or FALSE.", call. = FALSE)
  }
  if (!is.logical(drop_incomplete) || length(drop_incomplete) != 1 ||
      is.na(drop_incomplete)) {
    stop("`drop_incomplete` must be TRUE or FALSE.", call. = FALSE)
  }

  out <- as.data.frame(matches, stringsAsFactors = FALSE)

  # Keep rated surfaces; drop missing or unrated surfaces
  out <- out[!is.na(out$surface) & out$surface %in% surfaces, , drop = FALSE]

  # Players must be known for a rating update
  out <- out[!is.na(out$winner_name) & !is.na(out$loser_name) &
               out$winner_name != out$loser_name, , drop = FALSE]

  if ("score" %in% names(out)) {
    score <- as.character(out$score)
    score[is.na(score)] <- ""
    if (drop_walkovers) {
      out <- out[!grepl("W/O", score, fixed = TRUE), , drop = FALSE]
      score <- score[!grepl("W/O", score, fixed = TRUE)]
    }
    if (drop_incomplete) {
      out <- out[!grepl("RET|DEF", score), , drop = FALSE]
    }
  }

  if (nrow(out) == 0) {
    stop("No matches are left after cleaning. Check the `surfaces` argument ",
         "and the `surface` column.", call. = FALSE)
  }

  out$tourney_date <- as_elo_date(out$tourney_date, "tourney_date")

  # Order: date, then tournament, then round, then match number
  keys <- list(out$tourney_date)
  if ("tourney_id" %in% names(out)) keys <- c(keys, list(as.character(out$tourney_id)))
  if ("round" %in% names(out)) {
    round_levels <- c("RR", "Q1", "Q2", "Q3", "R128", "R64", "R32", "R16",
                      "QF", "SF", "BR", "F")
    rnd <- match(as.character(out$round), round_levels)
    rnd[is.na(rnd)] <- length(round_levels) + 1
    keys <- c(keys, list(rnd))
  }
  if ("match_num" %in% names(out)) keys <- c(keys, list(as.numeric(out$match_num)))
  out <- out[do.call(order, c(keys, list(method = "radix"))), , drop = FALSE]

  rownames(out) <- NULL
  out
}
