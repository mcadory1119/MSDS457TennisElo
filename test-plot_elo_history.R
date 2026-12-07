# plot_elo_history(): rating charts

test_that("it returns a ggplot with one line per player", {
  elo <- compute_elo(toy_matches())
  p <- plot_elo_history(elo, c("A", "C"))
  expect_s3_class(p, "ggplot")
  expect_setequal(levels(p$data$player), c("A", "C"))
})

test_that("surface plots use only matches on that surface", {
  elo <- compute_elo(toy_matches())
  p <- plot_elo_history(elo, "A", surface = "Hard")
  expect_true(all(p$data$surface == "Hard"))
})

test_that("bad inputs raise informative errors", {
  elo <- compute_elo(toy_matches())
  expect_error(plot_elo_history(elo, "Z"), "not found")
  expect_error(plot_elo_history(elo, 123), "character vector")
  expect_error(plot_elo_history(elo, paste("P", 1:9)), "at most 8")
  expect_error(plot_elo_history(elo, "B", surface = "Grass"), "None of these players")
  expect_error(plot_elo_history(elo, "A", surface = "Sand"), "must be one of")
})
