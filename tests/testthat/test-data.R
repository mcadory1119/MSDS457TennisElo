# The bundled atp_matches dataset

test_that("atp_matches has the documented shape and columns", {
  expect_s3_class(atp_matches, "data.frame")
  expect_equal(nrow(atp_matches), 8168)
  expect_equal(ncol(atp_matches), 16)
  expect_true(all(c("tourney_date", "surface", "winner_name", "loser_name")
                  %in% names(atp_matches)))
})

test_that("atp_matches columns have the documented types", {
  expect_s3_class(atp_matches$tourney_date, "Date")
  expect_true(is.ordered(atp_matches$round))
  expect_type(atp_matches$incomplete, "logical")
  expect_type(atp_matches$winner_rank, "integer")
})

test_that("atp_matches is clean and in play order", {
  expect_setequal(unique(atp_matches$surface), c("Hard", "Clay", "Grass"))
  expect_false(any(atp_matches$score == "W/O"))
  expect_false(is.unsorted(atp_matches$tourney_date))
  expect_false(anyNA(atp_matches$winner_name))
  expect_false(anyNA(atp_matches$loser_name))
})
