# MSDS457TennisElo 1.0.0

* First complete release for the MSDS 457 final project.
* New functions: `prep_matches()`, `compute_elo()`, `top_players()`,
  `predict_match()`, and `plot_elo_history()`.
* New dataset: `atp_matches`, 8,168 ATP tour-level singles matches from
  2023 to 2025, derived from Jeff Sackmann's tennis_atp data (CC BY-NC-SA 4.0).
* Surface ratings start at a player's overall rating the first time they
  play on a surface.
* Added a vignette, `vignette("tennis-elo")`, and a full testthat suite.

# MSDS457TennisElo 0.1.0

* Initial version with `elo_expected()` and `elo_update()`.
