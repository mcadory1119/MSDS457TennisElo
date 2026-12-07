# predict_match(): matchup forecasts

test_that("win probabilities sum to 1 and follow elo_expected()", {
  elo <- compute_elo(toy_matches())
  out <- predict_match(elo, "A", "C", surface = "Grass")
  expect_equal(sum(out$win_prob), 1)
  expect_equal(out$win_prob[1], 0.5346323, tolerance = 1e-6)
  expect_equal(out$surface, c("Grass", "Grass"))
})

test_that("swapping players swaps the probabilities", {
  elo <- compute_elo(toy_matches())
  ac <- predict_match(elo, "A", "C", surface = "Clay")
  ca <- predict_match(elo, "C", "A", surface = "Clay")
  expect_equal(ac$win_prob, rev(ca$win_prob))
})

test_that("the surface changes the prediction", {
  elo <- compute_elo(toy_matches())
  clay  <- predict_match(elo, "A", "C", surface = "Clay")$win_prob[1]
  grass <- predict_match(elo, "A", "C", surface = "Grass")$win_prob[1]
  expect_gt(clay, grass)
})

test_that("as_of uses ratings from that date", {
  elo <- compute_elo(toy_matches())
  out <- predict_match(elo, "A", "B", as_of = "2025-01-06")
  expect_equal(out$rating, c(1516, 1484))
})

test_that("bad inputs raise informative errors", {
  elo <- compute_elo(toy_matches())
  expect_error(predict_match(elo, "A", "A"), "different players")
  expect_error(predict_match(elo, "A", "Z"), "not found")
  expect_error(predict_match(elo, "A", c("B", "C")), "single")
  expect_error(predict_match(elo, "A", "B", surface = "Overall"), "must be one of")
  expect_error(predict_match(list(), "A", "B"), "compute_elo")
})

test_that("a misspelled name suggests the closest match", {
  elo <- compute_elo(atp_matches[1:2000, ])
  expect_error(predict_match(elo, "Carlos Alcarez", "Jannik Sinner"),
               "Carlos Alcaraz")
})
