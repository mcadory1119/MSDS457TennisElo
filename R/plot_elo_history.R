#' Plot players' Elo ratings over time
#'
#' Draws a line chart of how one or more players' ratings changed match by
#' match. Use `surface = "Overall"` for the overall rating, or a surface name
#' to follow that surface's rating, which only changes when the player plays
#' on that surface.
#'
#' @param elo Ratings from [compute_elo()].
#' @param players Character vector of one to eight player names, exactly as
#'   they appear in the data.
#' @param surface One of `"Overall"`, `"Hard"`, `"Clay"`, or `"Grass"` (any
#'   capitalization). Defaults to `"Overall"`.
#'
#' @return A [ggplot2::ggplot()] object, which you can print, save with
#'   [ggplot2::ggsave()], or customize with further ggplot2 layers.
#' @seealso [compute_elo()], [top_players()]
#' @export
#'
#' @examples
#' \donttest{
#' elo <- compute_elo(atp_matches)
#' plot_elo_history(elo, c("Jannik Sinner", "Carlos Alcaraz", "Novak Djokovic"))
#'
#' # Clay-court ratings only
#' plot_elo_history(elo, c("Carlos Alcaraz", "Casper Ruud"), surface = "Clay")
#' }
plot_elo_history <- function(elo, players, surface = "Overall") {
  check_elo(elo)
  surface <- check_surface(surface, allow_overall = TRUE)
  if (!is.character(players) || length(players) == 0) {
    stop("`players` must be a character vector of player names.", call. = FALSE)
  }
  players <- unique(players)
  if (length(players) > 8) {
    stop("Plot at most 8 players at once so the lines stay readable.",
         call. = FALSE)
  }
  check_players(players, unique(elo$player))

  hist <- unclass_elo(elo)
  hist <- hist[hist$player %in% players, , drop = FALSE]
  if (surface == "Overall") {
    hist$rating <- hist$rating_post
    y_label <- "Overall Elo rating"
  } else {
    hist <- hist[hist$surface == surface, , drop = FALSE]
    if (nrow(hist) == 0) {
      stop("None of these players have played on ", surface, ".", call. = FALSE)
    }
    hist$rating <- hist$surface_rating_post
    y_label <- paste(surface, "court Elo rating")
  }
  hist$player <- factor(hist$player, levels = players)

  ggplot2::ggplot(
    hist,
    ggplot2::aes(x = .data$tourney_date, y = .data$rating, color = .data$player)
  ) +
    ggplot2::geom_line(linewidth = 0.8) +
    ggplot2::labs(
      x = NULL,
      y = y_label,
      color = NULL,
      title = paste0("Elo rating history (", surface, ")")
    ) +
    ggplot2::theme_minimal(base_size = 12) +
    ggplot2::theme(legend.position = "top",
                   panel.grid.minor = ggplot2::element_blank())
}
