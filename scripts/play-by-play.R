# Install and Load Packages 
# install.packages(c("wehoop", "tidyverse", "writexl", "readxl"))

library(tidyverse)
library(writexl)
library(readxl)
library(ggplot2)

#---------------------------------------------------------
# Download all WNBA Seasons from 2002 to 2025 
#---------------------------------------------------------
# This pulls all available WNBA play-by-play seasons from wehoop datasource on Github.
# Optional live refresh. The frozen public analysis does not need network access.
dir.create("refresh",showWarnings=FALSE)
snapshot <- Sys.getenv("WNBA_SHOTS")
if (nzchar(snapshot)) {
  # The original export already contains only shooting plays.
  wnba_pbp_all <- readr::read_csv(snapshot,show_col_types=FALSE) |> mutate(shooting_play=TRUE)
} else {
  wnba_pbp_all <- wehoop::load_wnba_pbp(seasons = 2002:2025)
}

glimpse(wnba_pbp_all)

#---------------------------------------------------------
# Team Abbreviation Change to Real Team Name
#---------------------------------------------------------
team_lookup <- tibble(
  team_abbrev = c(
    "ATL", "CHI", "CON", "DAL", "IND", "LAS", "LA", "LOS",
    "MIN", "NY", "NYL", "PHO", "PHX", "SEA", "SAS", "SA",
    "TUL", "DET", "HOU", "MIA", "ORL", "POR", "SAC", "UTA", "WAS"
  ),
  team_name = c(
    "Atlanta Dream", "Chicago Sky", "Connecticut Sun", "Dallas Wings",
    "Indiana Fever", "Las Vegas Aces", "Los Angeles Sparks", "Los Angeles Sparks",
    "Minnesota Lynx", "New York Liberty", "New York Liberty", "Phoenix Mercury",
    "Phoenix Mercury", "Seattle Storm", "San Antonio Stars", "San Antonio Stars",
    "Tulsa Shock", "Detroit Shock", "Houston Comets", "Miami Sol",
    "Orlando Miracle", "Portland Fire", "Sacramento Monarchs", "Utah Starzz",
    "Washington Mystics"
  )
)

#---------------------------------------------------------
# All seasons into Shot Types Datasets 
#---------------------------------------------------------
wnba_shots_all <- wnba_pbp_all %>%
  filter(shooting_play == TRUE) %>%
  select(
    game_id,
    game_date,
    season,
    team_id,
    type_text,
    text,
    score_value,
    scoring_play,
    coordinate_x,
    coordinate_y,
    home_team_abbrev,
    away_team_abbrev
  ) %>%
  filter(!grepl("Free Throw", type_text)) %>%
  mutate(
    player_name = sub("^(.*?)\\s+(made|missed).*", "\\1", text),
    shot_value2 = case_when(
      grepl("three point", text, ignore.case = TRUE) ~ "3PT",
      TRUE ~ "2PT"
    ),
    made_miss2 = case_when(
      grepl("misses", text, ignore.case = TRUE) ~ "Missed",
      grepl("makes|made", text, ignore.case = TRUE) ~ "Made",
      scoring_play == TRUE ~ "Made",
      TRUE ~ "Missed"
    ),
    shot_zone3 = case_when(
      shot_value2 == "3PT" & abs(coordinate_y) >= 22 ~ "Corner 3",
      shot_value2 == "3PT" ~ "Above-the-Break 3",
      grepl(
        "Layup|Finger Roll|Tip Shot|Putback|Alley Oop|Cutting Layup|Running Layup|Reverse Layup",
        type_text,
        ignore.case = TRUE
      ) ~ "At Rim",
      grepl("Hook|Floating|Driving", type_text, ignore.case = TRUE) ~ "Paint",
      shot_value2 == "2PT" ~ "Mid-Range",
      TRUE ~ "Other"
    ),
    shooting_team_abbrev = case_when(
      coordinate_x < 0 ~ away_team_abbrev,
      coordinate_x >= 0 ~ home_team_abbrev,
      TRUE ~ NA_character_
    )
  ) %>%
  left_join(
    team_lookup %>% rename(home_team_abbrev = team_abbrev, home_team_name = team_name),
    by = "home_team_abbrev"
  ) %>%
  left_join(
    team_lookup %>% rename(away_team_abbrev = team_abbrev, away_team_name = team_name),
    by = "away_team_abbrev"
  ) %>%
  left_join(
    team_lookup %>% rename(shooting_team_abbrev = team_abbrev, shooting_team_name = team_name),
    by = "shooting_team_abbrev"
  ) %>%
  select(
    game_id,
    game_date,
    season,
    team_id,
    player_name,
    type_text,
    text,
    score_value,
    scoring_play,
    coordinate_x,
    coordinate_y,
    home_team_abbrev,
    home_team_name,
    away_team_abbrev,
    away_team_name,
    shooting_team_abbrev,
    shooting_team_name,
    shot_value2,
    made_miss2,
    shot_zone3
  )

# Check the full cleaned dataset
glimpse(wnba_shots_all)
table(wnba_shots_all$season)
table(wnba_shots_all$shot_zone3)
table(wnba_shots_all$shooting_team_name, useNA = "ifany")

#---------------------------------------------------------
# 2002-2025 Summaries
#---------------------------------------------------------
wnba_shot_summary_all <- wnba_shots_all %>%
  group_by(season, shot_zone3) %>%
  summarise(
    attempts = n(),
    made = sum(made_miss2 == "Made", na.rm = TRUE),
    missed = sum(made_miss2 == "Missed", na.rm = TRUE),
    .groups = "drop"
  ) %>%
  group_by(season) %>%
  mutate(
    season_total_attempts = sum(attempts),
    shot_prop = attempts / season_total_attempts,
    fg_pct = made / attempts,
    shot_prop_pct = shot_prop * 100,
    fg_pct_pct = fg_pct * 100
  ) %>%
  ungroup()

write.csv(wnba_shot_summary_all, "refresh/summary.csv", row.names=FALSE)
# View the final summary table
wnba_shot_summary_all

#---------------------------------------------------------
# Convert/Export Data into ".xlsx" files
#---------------------------------------------------------
if (interactive()) {
write_xlsx(wnba_shots_all, "refresh/wnba_shots_all_2002_2025.xlsx")
write_xlsx(wnba_shot_summary_all, "refresh/wnba_shot_summary_all_2002_2025.xlsx")

#---------------------------------------------------------
# Open the saved ".xlsx" files in R
#---------------------------------------------------------
wnba_shots_all_open <- read_xlsx("refresh/wnba_shots_all_2002_2025.xlsx")


wnba_shot_summary_all_open <- read_xlsx("refresh/wnba_shot_summary_all_2002_2025.xlsx")


#---------------------------------------------------------
}
# Example plot 
#---------------------------------------------------------
ggplot(wnba_shot_summary_all, aes(x = season, y = shot_prop, color = shot_zone3)) +
  geom_line(linewidth = 1) +
  labs(
    title = "WNBA Shot Selection Over Time (2002-2025)",
    x = "Season",
    y = "Proportion of Attempts",
    color = "Shot Zone"
  ) +
  theme_minimal()

