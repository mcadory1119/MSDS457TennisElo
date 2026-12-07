#' Predict the winner of a match between two players
#'
#' Estimates each player's chance of winning a match on a given surface,
#' using their blended ratings (see [compute_elo()]) as of a chosen date and
#' the standard Elo win-probability formula in [elo_expected()].
#'
#' @param elo Ratings from [compute_elo()].
#' @param player1,player2 Character. Player names exactly as they appear in
#'   the data, for example `"Carlos Alcaraz"`. If a name is not found, the
#'   error message suggests close matches.
#' @param surface One of `"Hard"`, `"Clay"`, or `"Grass"` (any
#'   capitalization). Defaults to `"Hard"`.
#' @param as_of Optional date. Use ratings as of this date, for example the
#'   day before a tournament starts. Defaults to `NULL`, the latest ratings.
#'
#' @return A data frame with two rows, one per player, and the columns
#'   `player`, `surface`, `rating` (blended rating), and `win_prob`
#'   (probability of winning). The two probabilities sum to 1.
#' @seealso [compute_elo()], [elo_expected()], [top_players()]
#' @export
#'
#' @examples
#' \donttest{
#' elo <- compute_elo(atp_matches)
#'
#' # A Wimbledon final rematch
#' predict_match(elo, "Jannik Sinner", "Carlos Alcaraz", surface = "Grass")
#'
#' # The same matchup on clay
#' predict_match(elo, "Jannik Sinner", "Carlos Alcaraz", surface = "Clay")
#' }
predict_match <- function(elo,
                          player1,
                          player2,
                          surface = "Hard",
                          as_of = NULL) {
  check_elo(elo)
  check_string(player1, "player1")
  check_string(player2, "player2")
  if (identical(player1, player2)) {
    stop("`player1` and `player2` must be different players.", call. = FALSE)
  }
  surface <- check_surface(surface)

  r <- latest_ratings(elo, as_of = as_of)
  check_players(c(player1, player2), r$player)

  rating <- r[[surface]][match(c(player1, player2), r$player)]
  p1 <- elo_expected(rating[1], rating[2], scale = attr(elo, "scale"))

  data.frame(
    player = c(player1, player2),
    surface = surface,
    rating = round(rating, 1),
    win_prob = c(p1, 1 - p1),
    stringsAsFactors = FALSE
  )
}
