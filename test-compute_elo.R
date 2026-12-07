# compute_elo(): match-by-match ratings

test_that("output has two rows per match and the tennis_elo class", {
  elo <- compute_elo(toy_matches())
  expect_s3_class(elo, "tennis_elo")
  expect_equal(nrow(elo), 2 * nrow(toy_matches()))
  expect_equal(attr(elo, "k"), 32)
  expect_equal(attr(elo, "surface_weight"), 0.5)
})

test_that("the first match matches elo_update() by hand", {
  elo <- compute_elo(toy_matches())
  expect_equal(elo$rating_post[1:2], c(1516, 1484))
  expect_equal(elo$won[1:2], c(TRUE, FALSE))
})

test_that("later matches use updated ratings", {
  elo <- compute_elo(toy_matches())
  # B enters match 2 with the 1484 earned in match 1
  expect_equal(elo$rating_pre[elo$match_id == 2 & elo$player == "B"], 1484)
  expect_equal(elo$rating_post[elo$match_id == 2 & elo$player == "B"],
               1500.7363, tolerance = 1e-4)
})

test_that("rating points are conserved in every match", {
  elo <- compute_elo(atp_matches[1:500, ])
  pre  <- tapply(elo$rating_pre,  elo$match_id, sum)
  post <- tapply(elo$rating_post, elo$match_id, sum)
  expect_equal(unname(pre), unname(post))
})

test_that("a first match on a new surface starts from the overall rating", {
  elo <- compute_elo(toy_matches())
  a_clay <- elo[elo$match_id == 3 & elo$player == "A", ]
  expect_equal(a_clay$surface_rating_pre, a_clay$rating_pre)
  expect_equal(a_clay$surface_rating_pre, 1516)
})

test_that("surface_weight = 0 makes the blended rating equal overall", {
  elo <- compute_elo(toy_matches(), surface_weight = 0)
  expect_equal(elo$blended_post, elo$rating_post)
})

test_that("a single match is handled", {
  elo <- compute_elo(toy_matches()[1, ])
  expect_equal(nrow(elo), 2)
})

test_that("bad inputs raise informative errors", {
  expect_error(compute_elo("matches"), "data frame")
  expect_error(compute_elo(toy_matches()[, -5]), "missing required column")
  expect_error(compute_elo(toy_matches()[0, ]), "no rows")
  expect_error(compute_elo(toy_matches(), k = 0), "positive")
  expect_error(compute_elo(toy_matches(), surface_weight = 1.5), "between 0 and 1")
  expect_error(compute_elo(toy_matches()[4:1, ]), "sorted by date")
  self_match <- toy_matches()
  self_match$loser_name[1] <- "A"
  expect_error(compute_elo(self_match), "play themselves")
  carpet <- toy_matches()
  carpet$surface[2] <- "Carpet"
  expect_error(compute_elo(carpet), "prep_matches")
})
