# top_players(): rankings

test_that("players are ranked from highest to lowest rating", {
  elo <- compute_elo(toy_matches())
  out <- top_players(elo, min_matches = 0)
  expect_equal(out$player, c("A", "B", "C"))
  expect_equal(out$rank, 1:3)
  expect_false(is.unsorted(rev(out$rating)))
})

test_that("surface rankings use the blended rating", {
  elo <- compute_elo(toy_matches())
  clay <- top_players(elo, surface = "clay", min_matches = 0)
  expect_equal(clay$rating[clay$player == "A"], 1521.1, tolerance = 1e-6)
  # B has never played on clay, so B's clay rating equals B's overall rating
  expect_equal(clay$rating[clay$player == "B"], 1500.7, tolerance = 1e-6)
  expect_equal(clay$surface_matches[clay$player == "B"], 0)
})

test_that("n, min_matches, and as_of filter the results", {
  elo <- compute_elo(toy_matches())
  expect_equal(nrow(top_players(elo, n = 2, min_matches = 0)), 2)
  expect_equal(top_players(elo, min_matches = 3)$player, c("A", "C"))
  early <- top_players(elo, as_of = "2025-01-10", min_matches = 0)
  expect_setequal(early$player, c("A", "B"))
})

test_that("bad inputs raise informative errors", {
  elo <- compute_elo(toy_matches())
  expect_error(top_players(toy_matches()), "compute_elo")
  expect_error(top_players(elo, surface = "Sand"), "must be one of")
  expect_error(top_players(elo, n = 0), "whole number")
  expect_error(top_players(elo, n = 2.5), "whole number")
  expect_error(top_players(elo, min_matches = 100), "lower")
  expect_error(top_players(elo, as_of = "2020-01-01"), "No matches on or before")
  expect_error(top_players(elo, as_of = "last year"), "must be a date")
})
