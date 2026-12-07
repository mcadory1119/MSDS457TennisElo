# Small, hand-checkable match data shared by the tests.
toy_matches <- function() {
  data.frame(
    tourney_date = as.Date(c("2025-01-06", "2025-01-13", "2025-05-26", "2025-06-30")),
    tourney_name = c("T1", "T2", "T3", "T4"),
    surface      = c("Hard", "Hard", "Clay", "Grass"),
    round        = "F",
    winner_name  = c("A", "B", "A", "C"),
    loser_name   = c("B", "C", "C", "A"),
    stringsAsFactors = FALSE
  )
}
