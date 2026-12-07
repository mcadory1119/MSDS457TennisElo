#' Rank the highest-rated players
#'
#' Lists the top players by Elo rating as of a given date, either overall or
#' on one surface. Surface rankings use the blended rating described in
#' [compute_elo()].
#'
#' @param elo Ratings from [compute_elo()].
#' @param surface One of `"Overall"`, `"Hard"`, `"Clay"`, or `"Grass"`
#'   (any capitalization). Defaults to `"Overall"`.
#' @param n Whole number. How many players to return. Defaults to 10.
#' @param as_of Optional date. Rank players using only matches played on or
#'   before this date, for example `"2024-12-31"` for the end of the 2024
#'   season. Defaults to `NULL`, which uses every match.
#' @param min_matches Whole number. Only players with at least this many
#'   matches (on any surface) are ranked, which screens out players whose
#'   ratings are based on very little data. Defaults to 20.
#'
#' @return A data frame with one row per player and the columns `rank`,
#'   `player`, `rating`, `matches` (all surfaces), and `surface_matches`
#'   (on the chosen surface; equal to `matches` for `"Overall"`).
#' @seealso [compute_elo()], [predict_match()]
#' @export
#'
#' @examples
#' \donttest{
#' elo <- compute_elo(atp_matches)
#'
#' # Best players right now, overall and on grass
#' top_players(elo)
#' top_players(elo, surface = "Grass", n = 5)
#'
#' # Top clay-court players at the end of the 2024 season
#' top_players(elo, surface = "Clay", as_of = "2024-12-31")
#' }
top_players <- function(elo,
                        surface = "Overall",
                        n = 10,
                        as_of = NULL,
                        min_matches = 20) {
  check_elo(elo)
  surface <- check_surface(surface, allow_overall = TRUE)
  check_whole_number(n, "n", min = 1)
  check_whole_number(min_matches, "min_matches", min = 0)

  r <- latest_ratings(elo, as_of = as_of)
  r <- r[r$matches >= min_matches, , drop = FALSE]
  if (nrow(r) == 0) {
    stop("No players have at least ", min_matches, " matches. Try a lower ",
         "`min_matches`.", call. = FALSE)
  }

  if (surface == "Overall") {
    rating <- r$overall
    surface_matches <- r$matches
  } else {
    rating <- r[[surface]]
    surface_matches <- r[[paste0(surface, "_matches")]]
  }

  out <- data.frame(
    player = r$player,
    rating = round(rating, 1),
    matches = r$matches,
    surface_matches = surface_matches,
    stringsAsFactors = FALSE
  )
  out <- out[order(-rating), , drop = FALSE]
  out <- utils::head(out, n)
  out <- cbind(rank = seq_len(nrow(out)), out)
  rownames(out) <- NULL
  out
}
