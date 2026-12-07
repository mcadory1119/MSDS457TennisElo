#' Compute surface-adjusted Elo ratings across a set of matches
#'
#' Runs Elo ratings through every match in order and records each player's
#' rating before and after every match. Each player carries two ratings:
#'
#' * an **overall** rating, updated after every match on any surface, and
#' * a **surface** rating for each of hard, clay, and grass, updated only
#'   after matches on that surface.
#'
#' A player's surface rating starts at their overall rating the first time
#' they play on that surface, rather than at `initial_rating`. This keeps
#' surface ratings on the same scale as overall ratings, even on grass,
#' where the season is short and players log far fewer matches.
#'
#' The **blended** rating used for predictions and rankings combines the two:
#' `surface_weight * surface rating + (1 - surface_weight) * overall rating`.
#'
#' Both ratings are updated with [elo_update()] using the same K-factor.
#'
#' @param matches A data frame of matches with the columns `tourney_date`,
#'   `surface`, `winner_name`, and `loser_name`, already in the order the
#'   matches were played, such as [atp_matches] or the output of
#'   [prep_matches()]. Optional columns `tourney_name` and `round` are
#'   carried into the results.
#' @param k Numeric. K-factor passed to [elo_update()]. Defaults to 32.
#' @param surface_weight Numeric between 0 and 1. Weight on the surface
#'   rating in the blended rating. `0` ignores surface entirely; `1` uses
#'   only the surface rating. Defaults to 0.5.
#' @param initial_rating Numeric. Starting rating for a player's first
#'   match. Defaults to 1500.
#' @inheritParams elo_expected
#'
#' @return A data frame of class `tennis_elo` with two rows per match (one
#'   for each player) and the columns:
#'   \describe{
#'     \item{match_id}{Integer. Position of the match in the input.}
#'     \item{tourney_date, tourney_name, surface, round}{Match details.}
#'     \item{player, opponent}{Player names.}
#'     \item{won}{Logical. `TRUE` for the match winner.}
#'     \item{rating_pre, rating_post}{Overall rating before and after.}
#'     \item{surface_rating_pre, surface_rating_post}{Surface rating
#'       before and after.}
#'     \item{blended_post}{Blended rating after the match.}
#'   }
#'   The settings used are stored as attributes `k`, `surface_weight`,
#'   `initial_rating`, and `scale`. Pass the result to [top_players()],
#'   [predict_match()], or [plot_elo_history()].
#' @seealso [elo_update()] for the single-match update, and [top_players()],
#'   [predict_match()], and [plot_elo_history()] to use the results.
#' @export
#'
#' @examples
#' toy <- data.frame(
#'   tourney_date = as.Date(c("2025-01-06", "2025-01-13", "2025-06-30")),
#'   surface      = c("Hard", "Hard", "Grass"),
#'   winner_name  = c("Player A", "Player B", "Player A"),
#'   loser_name   = c("Player B", "Player C", "Player C")
#' )
#' compute_elo(toy)
#'
#' # Full 2023-2025 ATP data (about 8,000 matches; takes a few seconds)
#' \donttest{
#' elo <- compute_elo(atp_matches)
#' top_players(elo, surface = "Clay")
#' }
compute_elo <- function(matches,
                        k = 32,
                        surface_weight = 0.5,
                        initial_rating = 1500,
                        scale = 400) {
  check_columns(matches,
                c("tourney_date", "surface", "winner_name", "loser_name"))
  check_positive_number(k, "k")
  check_proportion(surface_weight, "surface_weight")
  check_ratings(initial_rating, "initial_rating")
  if (length(initial_rating) != 1) {
    stop("`initial_rating` must be a single number.", call. = FALSE)
  }
  check_positive_number(scale, "scale")
  if (nrow(matches) == 0) {
    stop("`matches` has no rows.", call. = FALSE)
  }

  winner  <- as.character(matches$winner_name)
  loser   <- as.character(matches$loser_name)
  surface <- as.character(matches$surface)
  if (anyNA(winner) || anyNA(loser)) {
    stop("`winner_name` and `loser_name` cannot contain missing values. ",
         "Run prep_matches() first.", call. = FALSE)
  }
  if (anyNA(surface) || !all(surface %in% elo_surfaces)) {
    stop("`surface` must be \"Hard\", \"Clay\", or \"Grass\" in every row. ",
         "Run prep_matches() first.", call. = FALSE)
  }
  if (any(winner == loser)) {
    stop("A player cannot play themselves; check rows ",
         paste(utils::head(which(winner == loser), 5), collapse = ", "), ".",
         call. = FALSE)
  }
  dates <- as_elo_date(matches$tourney_date, "tourney_date")
  if (is.unsorted(dates)) {
    stop("`matches` must be sorted by date. Run prep_matches() first.",
         call. = FALSE)
  }

  n <- nrow(matches)
  overall <- new.env(hash = TRUE, size = 2048L)
  surf    <- new.env(hash = TRUE, size = 4096L)

  rating_pre <- rating_post <- s_pre <- s_post <- numeric(2 * n)

  for (i in seq_len(n)) {
    w <- winner[i]
    l <- loser[i]
    sw_key <- paste(w, surface[i], sep = "\r")
    sl_key <- paste(l, surface[i], sep = "\r")

    ow <- get0(w, envir = overall, inherits = FALSE, ifnotfound = initial_rating)
    ol <- get0(l, envir = overall, inherits = FALSE, ifnotfound = initial_rating)
    # A first match on a surface starts from the player's overall rating
    sw <- get0(sw_key, envir = surf, inherits = FALSE, ifnotfound = ow)
    sl <- get0(sl_key, envir = surf, inherits = FALSE, ifnotfound = ol)

    upd_o <- elo_update(ow, ol, k = k, scale = scale)
    upd_s <- elo_update(sw, sl, k = k, scale = scale)

    assign(w, upd_o$winner, envir = overall)
    assign(l, upd_o$loser,  envir = overall)
    assign(sw_key, upd_s$winner, envir = surf)
    assign(sl_key, upd_s$loser,  envir = surf)

    j <- 2L * i - 1L
    rating_pre[j]  <- ow; rating_pre[j + 1L]  <- ol
    rating_post[j] <- upd_o$winner; rating_post[j + 1L] <- upd_o$loser
    s_pre[j]       <- sw; s_pre[j + 1L]       <- sl
    s_post[j]      <- upd_s$winner; s_post[j + 1L] <- upd_s$loser
  }

  idx <- rep(seq_len(n), each = 2)
  is_winner <- rep(c(TRUE, FALSE), times = n)
  optional <- function(col) {
    if (col %in% names(matches)) as.character(matches[[col]])[idx] else NA_character_
  }

  out <- data.frame(
    match_id            = idx,
    tourney_date        = dates[idx],
    tourney_name        = optional("tourney_name"),
    surface             = surface[idx],
    round               = optional("round"),
    player              = ifelse(is_winner, winner[idx], loser[idx]),
    opponent            = ifelse(is_winner, loser[idx], winner[idx]),
    won                 = is_winner,
    rating_pre          = rating_pre,
    rating_post         = rating_post,
    surface_rating_pre  = s_pre,
    surface_rating_post = s_post,
    blended_post        = surface_weight * s_post + (1 - surface_weight) * rating_post,
    stringsAsFactors    = FALSE
  )

  attr(out, "k") <- k
  attr(out, "surface_weight") <- surface_weight
  attr(out, "initial_rating") <- initial_rating
  attr(out, "scale") <- scale
  class(out) <- c("tennis_elo", "data.frame")
  out
}

#' @export
print.tennis_elo <- function(x, ...) {
  cat("<tennis_elo> Elo ratings for", length(unique(x$player)), "players across",
      max(x$match_id), "matches\n")
  cat("Dates:", format(min(x$tourney_date)), "to", format(max(x$tourney_date)),
      "| K =", attr(x, "k"), "| surface weight =", attr(x, "surface_weight"), "\n")
  cat("Use top_players(), predict_match(), or plot_elo_history() to explore.\n\n")
  print(utils::head(as.data.frame(unclass_elo(x)), 6), digits = 6)
  invisible(x)
}

# Drop the tennis_elo class but keep a plain data frame
unclass_elo <- function(x) {
  class(x) <- "data.frame"
  x
}

# Each player's most recent ratings, optionally as of a date. Internal.
latest_ratings <- function(elo, as_of = NULL) {
  hist <- unclass_elo(elo)
  if (!is.null(as_of)) {
    as_of <- as_elo_date(as_of, "as_of")
    if (length(as_of) != 1) stop("`as_of` must be a single date.", call. = FALSE)
    hist <- hist[hist$tourney_date <= as_of, , drop = FALSE]
    if (nrow(hist) == 0) {
      stop("No matches on or before ", format(as_of), ". The ratings start on ",
           format(min(elo$tourney_date)), ".", call. = FALSE)
    }
  }
  w <- attr(elo, "surface_weight")

  # Rows are in match order, so the last row per player is the latest
  last_row <- !duplicated(hist$player, fromLast = TRUE)
  out <- hist[last_row, c("player", "rating_post"), drop = FALSE]
  names(out)[2] <- "overall"
  out$matches <- as.integer(table(hist$player)[out$player])

  for (s in elo_surfaces) {
    hs <- hist[hist$surface == s, , drop = FALSE]
    last_s <- hs[!duplicated(hs$player, fromLast = TRUE), , drop = FALSE]
    raw <- last_s$surface_rating_post[match(out$player, last_s$player)]
    n_s <- as.integer(table(factor(hs$player, levels = out$player)))
    # No matches on this surface yet: the surface rating equals overall
    raw[is.na(raw)] <- out$overall[is.na(raw)]
    out[[s]] <- w * raw + (1 - w) * out$overall
    out[[paste0(s, "_matches")]] <- n_s
  }
  rownames(out) <- NULL
  out
}
