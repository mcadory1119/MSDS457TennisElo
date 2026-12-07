# Internal input checks shared by the package functions. Not exported.

check_ratings <- function(x, arg) {
  if (!is.numeric(x) || length(x) == 0 || anyNA(x)) {
    stop("`", arg, "` must be a non-empty numeric vector with no missing values.",
         call. = FALSE)
  }
  if (any(!is.finite(x))) {
    stop("`", arg, "` must contain only finite values.", call. = FALSE)
  }
  invisible(x)
}

check_positive_number <- function(x, arg) {
  if (!is.numeric(x) || length(x) != 1 || is.na(x) || !is.finite(x) || x <= 0) {
    stop("`", arg, "` must be a single positive number.", call. = FALSE)
  }
  invisible(x)
}

check_proportion <- function(x, arg) {
  if (!is.numeric(x) || length(x) != 1 || is.na(x) || x < 0 || x > 1) {
    stop("`", arg, "` must be a single number between 0 and 1.", call. = FALSE)
  }
  invisible(x)
}

check_whole_number <- function(x, arg, min = 0) {
  if (!is.numeric(x) || length(x) != 1 || is.na(x) || x < min || x != round(x)) {
    stop("`", arg, "` must be a single whole number of at least ", min, ".",
         call. = FALSE)
  }
  invisible(x)
}

check_string <- function(x, arg) {
  if (!is.character(x) || length(x) != 1 || is.na(x) || !nzchar(x)) {
    stop("`", arg, "` must be a single, non-empty character string.",
         call. = FALSE)
  }
  invisible(x)
}

# The surfaces the package rates. "Overall" is accepted where noted.
elo_surfaces <- c("Hard", "Clay", "Grass")

check_surface <- function(surface, allow_overall = FALSE) {
  choices <- if (allow_overall) c("Overall", elo_surfaces) else elo_surfaces
  if (!is.character(surface) || length(surface) != 1 || is.na(surface)) {
    stop("`surface` must be one of: ", paste(choices, collapse = ", "), ".",
         call. = FALSE)
  }
  # Accept any capitalisation, e.g. "clay" or "GRASS"
  match <- choices[tolower(choices) == tolower(surface)]
  if (length(match) == 0) {
    stop("`surface` must be one of: ", paste(choices, collapse = ", "),
         ". You supplied \"", surface, "\".", call. = FALSE)
  }
  match
}

check_columns <- function(data, required, arg = "matches") {
  if (!is.data.frame(data)) {
    stop("`", arg, "` must be a data frame.", call. = FALSE)
  }
  missing <- setdiff(required, names(data))
  if (length(missing) > 0) {
    stop("`", arg, "` is missing required column(s): ",
         paste(missing, collapse = ", "), ".", call. = FALSE)
  }
  invisible(data)
}

check_elo <- function(elo) {
  if (!inherits(elo, "tennis_elo")) {
    stop("`elo` must be the output of compute_elo().", call. = FALSE)
  }
  invisible(elo)
}

# Convert a date-like value (Date, "YYYY-MM-DD" text, or YYYYMMDD number).
as_elo_date <- function(x, arg) {
  if (inherits(x, "Date")) {
    out <- x
  } else if (is.numeric(x)) {
    out <- as.Date(as.character(x), format = "%Y%m%d")
  } else if (is.character(x)) {
    compact <- grepl("^[0-9]{8}$", x)
    out <- as.Date(rep(NA_character_, length(x)))
    out[compact] <- as.Date(x[compact], format = "%Y%m%d")
    out[!compact] <- as.Date(x[!compact], format = "%Y-%m-%d")
  } else {
    out <- as.Date(rep(NA_character_, length(x)))
  }
  if (length(out) == 0 || anyNA(out)) {
    stop("`", arg, "` must be a date, such as as.Date(\"2025-06-30\") or ",
         "\"2025-06-30\".", call. = FALSE)
  }
  out
}

# Stop with a helpful message if any player is not in the ratings.
check_players <- function(players, known) {
  if (!is.character(players) || length(players) == 0 || anyNA(players)) {
    stop("Player names must be given as a character vector.", call. = FALSE)
  }
  unknown <- setdiff(players, known)
  if (length(unknown) > 0) {
    hints <- vapply(unknown, function(p) {
      close <- utils::agrep(p, known, max.distance = 0.2, value = TRUE)
      if (length(close) == 0) {
        sprintf("\"%s\"", p)
      } else {
        sprintf("\"%s\" (did you mean %s?)", p,
                paste0("\"", utils::head(close, 3), "\"", collapse = " or "))
      }
    }, character(1))
    stop("Player(s) not found in the ratings: ", paste(hints, collapse = ", "),
         ". Names must match the data exactly, e.g. \"Novak Djokovic\".",
         call. = FALSE)
  }
  invisible(players)
}
