# run_isatpanel.R
# Runs isatpanel outside the notebook so long estimations don't block Jupyter.
# Started from the notebook via start_isatpanel(); can also be run by hand:
#   Rscript run_isatpanel.R <input.csv> <output.rds> <iis TRUE/FALSE> <fesis_step>

args <- commandArgs(trailingOnly = TRUE)
if (length(args) < 4) {
  stop("Usage: Rscript run_isatpanel.R <input.csv> <output.rds> <iis TRUE/FALSE> <fesis_step>")
}
in_csv     <- args[1]
out_rds    <- args[2]
use_iis    <- as.logical(args[3])
fesis_step <- as.integer(args[4])   # 1 = test for a break at every match, 3 = every 3rd match, ...

# Timestamped progress lines (go to stderr, which is written to the log immediately)
log_msg <- function(...) message(format(Sys.time(), "%Y-%m-%d %H:%M:%S"), " | ", ...)

suppressPackageStartupMessages(library(getspanel))

dat <- read.csv(in_csv, fileEncoding = "UTF-8", stringsAsFactors = FALSE)
dat <- dat[order(dat$period, dat$team), ]   # getspanel orders time by first appearance
log_msg("Loaded ", nrow(dat), " rows, ", length(unique(dat$team)), " teams, periods ",
        min(dat$period), "-", max(dat$period))
log_msg("Settings: iis = ", use_iis, ", fesis_step = ", fesis_step)

# Candidate break dates for FESIS: every k-th match of each team (NULL = all periods)
fesis_time <- NULL
if (fesis_step > 1) {
  ids <- sort(unique(dat$team))
  fesis_time <- lapply(ids, function(i) {
    p <- sort(dat$period[dat$team == i])
    p[seq(fesis_step, length(p), by = fesis_step)]
  })
  names(fesis_time) <- ids
}

log_msg("Starting isatpanel ...")
t0 <- Sys.time()

res <- tryCatch(
  isatpanel(
    data = dat,
    formula = xgd ~ home + opp_form,   # same model as in the notebook
    index = c("team", "period"),
    effect = "twoways",
    fesis = TRUE,
    fesis_time = fesis_time,
    iis = use_iis,
    t.pval = 0.001,
    plot = FALSE,
    print.searchinfo = TRUE,
    turbo = TRUE
  ),
  error = function(e) {
    log_msg("ERROR: ", conditionMessage(e))
    quit(status = 1)
  }
)

minutes <- round(as.numeric(difftime(Sys.time(), t0, units = "mins")), 1)
log_msg("Finished after ", minutes, " minutes")

saveRDS(res, out_rds)
log_msg("Saved result to ", out_rds)

print(res)
print(get_indicators(res))
log_msg("DONE")
