# Optional local audit. Set WNBA_DIR to the directory containing both exports.
library(data.table)
root <- Sys.getenv("WNBA_DIR")
stopifnot(nzchar(root))
read_export <- function(suffix) {
  file <- paste0("wnba_shots_all_2002_2025",suffix,".csv")
  fread(file.path(root,file))
}
first <- read_export("")
second <- read_export("_v2")
# Validate alignment before borrowing fields. Never stack overlapping attempts.
keys <- c("game_id","season","text","shot_value2","made_miss2","shot_zone3")
stopifnot(nrow(first)==734664L, nrow(first)==nrow(second),
          all(vapply(keys,function(k) identical(first[[k]],second[[k]]),logical(1))))
second[, player_name := first$player_name]
stopifnot(all(second$shot_value2 %in% c("2PT","3PT")),
          all(second$made_miss2 %in% c("Made","Missed")))
counts <- second[,.(attempts=.N, made=sum(made_miss2=="Made")),
                 by=.(season,zone=shot_zone3)][order(season,zone)]
stopifnot(sum(counts[zone %in% c("Corner 3","Above-the-Break 3"),attempts])==
          sum(second$shot_value2=="3PT"))
dir.create("refresh",showWarnings=FALSE)
fwrite(counts,"refresh/zones.csv")
