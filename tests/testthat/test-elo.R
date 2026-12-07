# elo_expected() and elo_update(): the core rating math

test_that("equal ratings give a 50% chance", {
  expect_equal(elo_expected(1500, 1500), 0.5)
})

test_that("a 200-point favorite wins about 76% of the time", {
  expect_equal(elo_expected(1700, 1500), 0.7597469, tolerance = 1e-6)
})

test_that("expected probabilities are symmetric", {
  expect_equal(elo_expected(1700, 1500) + elo_expected(1500, 1700), 1)
})

test_that("elo_expected() is vectorized and recycles length-1 inputs", {
  out <- elo_expected(c(1600, 1700, 1800), 1700)
  expect_length(out, 3)
  expect_equal(out[2], 0.5)
  expect_true(all(diff(out) > 0))
})

test_that("a smaller scale makes the same gap more decisive", {
  expect_gt(elo_expected(1600, 1500, scale = 200), elo_expected(1600, 1500))
})

test_that("equal players move 16 points with k = 32", {
  out <- elo_update(1500, 1500)
  expect_equal(out$winner, 1516)
  expect_equal(out$loser, 1484)
})

test_that("rating points are conserved and upsets move more", {
  upset <- elo_update(1400, 1600)
  expect_equal(upset$winner + upset$loser, 3000)
  expect_gt(upset$winner - 1400, elo_update(1600, 1400)$winner - 1600)
})

test_that("k sets the maximum change", {
  big_upset <- elo_update(1000, 3000, k = 20)
  expect_lt(big_upset$winner - 1000, 20)
  expect_equal(big_upset$winner - 1000, 20, tolerance = 1e-3)
})

test_that("bad inputs raise errors", {
  expect_error(elo_expected("a", 1500), "numeric")
  expect_error(elo_expected(c(1, 2), c(1, 2, 3)), "same length")
  expect_error(elo_expected(1500, numeric(0)), "non-empty")
  expect_error(elo_expected(Inf, 1500), "finite")
  expect_error(elo_expected(1500, 1500, scale = 0), "positive")
  expect_error(elo_update(1500, 1500, k = -5), "positive")
  expect_error(elo_update(NA, 1500), "missing")
})
