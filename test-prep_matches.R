# prep_matches(): cleaning and ordering

raw_matches <- function() {
  data.frame(
    tourney_id   = "2025-001",
    tourney_date = 20250106,
    surface      = c("Hard", "Hard", "Carpet", NA, "Hard"),
    round        = c("F", "SF", "SF", "QF", "QF"),
    match_num    = c(5, 4, 3, 2, 1),
    winner_name  = c("A", "A", "C", "E", "A"),
    loser_name   = c("B", "D", "B", "F", "G"),
    score        = c("6-4 6-4", "W/O", "6-3 6-3", "6-1 6-1", "6-2 2-1 RET"),
    stringsAsFactors = FALSE
  )
}

test_that("walkovers and unrated or missing surfaces are dropped", {
  out <- prep_matches(raw_matches())
  expect_equal(nrow(out), 2)
  expect_false(any(out$score == "W/O"))
  expect_true(all(out$surface == "Hard"))
})

test_that("numeric YYYYMMDD dates become Date objects", {
  out <- prep_matches(raw_matches())
  expect_s3_class(out$tourney_date, "Date")
  expect_equal(out$tourney_date[1], as.Date("2025-01-06"))
})

test_that("matches are ordered by round within a tournament", {
  out <- prep_matches(raw_matches())
  expect_equal(out$round, c("QF", "F"))
})

test_that("drop_incomplete removes retirements", {
  out <- prep_matches(raw_matches(), drop_incomplete = TRUE)
  expect_equal(nrow(out), 1)
  expect_false(any(grepl("RET", out$score)))
})

test_that("surfaces can be filtered and are case-insensitive", {
  out <- prep_matches(atp_matches, surfaces = "grass")
  expect_true(all(out$surface == "Grass"))
  expect_gt(nrow(out), 0)
})

test_that("the bundled data passes through unchanged", {
  out <- prep_matches(atp_matches)
  expect_equal(nrow(out), nrow(atp_matches))
  expect_equal(out$match_num, atp_matches$match_num)
  expect_equal(out$tourney_id, atp_matches$tourney_id)
})

test_that("a data frame without score, round, or match_num still works", {
  out <- prep_matches(toy_matches()[4:1, c("tourney_date", "surface",
                                           "winner_name", "loser_name")])
  expect_false(is.unsorted(out$tourney_date))
})

test_that("bad inputs raise informative errors", {
  expect_error(prep_matches(list(a = 1)), "data frame")
  expect_error(prep_matches(raw_matches()[, -1 * which(names(raw_matches()) == "surface")]),
               "missing required column")
  expect_error(prep_matches(raw_matches(), surfaces = "Sand"), "must be one of")
  expect_error(prep_matches(raw_matches(), surfaces = "Clay"), "No matches are left")
  expect_error(prep_matches(raw_matches(), drop_walkovers = "yes"), "TRUE or FALSE")
  bad_date <- raw_matches()
  bad_date$tourney_date <- "not a date"
  expect_error(prep_matches(bad_date), "must be a date")
})
