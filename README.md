# MSDS457TennisElo

**Surface-adjusted Elo ratings for professional tennis in R.**

MSDS457TennisElo rates ATP players using the Elo system, which is the same
approach chess uses, and adapts it for tennis by tracking how each player
performs on hard courts, clay, and grass. With a few lines of code, you can
rank the best players on any surface, estimate who wins a matchup, and chart
how a player's level has changed over time.

## Who it's for

- **Sports analysts and students** who want a transparent, reproducible
  player-rating model they can inspect and adjust.
- **Tennis fans** who want data-driven answers to questions like "Who is the
  best clay-court player right now?"
- **R users** looking for a worked example of a tested, documented sports
  analytics package.

## How Elo works

Every player starts at 1,500 points. After each match, the winner takes
points from the loser, and upsets move more points than expected results.
The gap between two ratings converts directly into a win probability. A
player rated 200 points higher wins about 76% of the time.

This package keeps an **overall** rating and a separate **surface** rating
for each of hard, clay, and grass, then **blends** the two (50/50 by default)
for rankings and predictions.

## Installation

```r
# install.packages("devtools")
devtools::install_github("mcadory1119/MSDS457TennisElo", build_vignettes = TRUE)
```

## Quick start

```r
library(MSDS457TennisElo)

# 1. Rate every match in the bundled 2023-2025 ATP data
elo <- compute_elo(atp_matches)

# 2. Who's best on clay right now?
top_players(elo, surface = "Clay", n = 5)

# 3. Who wins a Sinner-Alcaraz match on grass?
predict_match(elo, "Jannik Sinner", "Carlos Alcaraz", surface = "Grass")

# 4. How have the top three's ratings moved?
plot_elo_history(elo, c("Jannik Sinner", "Carlos Alcaraz", "Novak Djokovic"))
```

The core math is also available on its own:

```r
elo_expected(1700, 1500)   # 0.76: probability the 1700-rated player wins
elo_update(1400, 1600)     # an upset: the winner gains about 24 points
```

For a full walkthrough, see the vignette:
`vignette("tennis-elo", package = "MSDS457TennisElo")`.

## Functions

| Function | What it does |
| --- | --- |
| `elo_expected()` | Win probability from two ratings |
| `elo_update()` | Updates two ratings after one match |
| `prep_matches()` | Cleans and orders raw match data |
| `compute_elo()` | Rates every match, overall and by surface |
| `top_players()` | Ranks the best players, overall or by surface, as of any date |
| `predict_match()` | Win probabilities for a matchup on a surface |
| `plot_elo_history()` | Line chart of players' ratings over time |

## Data

`atp_matches` contains 8,168 ATP tour-level singles matches from the 2023
through 2025 seasons (Grand Slams, Masters 1000s, ATP 250/500 events, the ATP
Finals, and the 2024 Olympics). Walkovers, Davis Cup, and the Next Gen Finals
are excluded. See `?atp_matches` for every column, and
`data-raw/atp_matches.R` for the cleaning script.

**Source and license:** The data is derived from Jeff Sackmann's
[tennis_atp](https://github.com/JeffSackmann/tennis_atp) project (Tennis
Abstract), accessed through an
[archived mirror](https://huggingface.co/datasets/Aneeshers/tennis-sackmann-archive),
and is licensed under
[CC BY-NC-SA 4.0](https://creativecommons.org/licenses/by-nc-sa/4.0/). It may
be used for non-commercial purposes with attribution. The package code is
MIT-licensed; the MIT license does not cover the data. See `inst/COPYRIGHTS`.

## Author

Ryenn McAdory. Built for MSDS 457 (Sports Analytics), Northwestern
University.
