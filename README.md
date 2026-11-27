# Coach changes as structural breaks: code and results

Group project, People Analytics. This repository holds the code and the result files of our
getspanel analysis: do the structural breaks that `isatpanel` finds in team performance
(expected-goal difference, `xgd`) line up with mid-season coach changes? Premier League,
Bundesliga and La Liga, seasons 2014/15 to 2023/24.

The results are pushed from the notebook itself (section 10), so this repository always shows the
state of the last finished set of runs.

## What's where

| Path | What it is |
|---|---|
| `results/` | The final tables from section 9. **Start here.** |
| `runs/` | One set of files per `isatpanel` run (see below) |
| `data/merged_final_top3.parquet` | The full match panel from section 6: one row per team per match, with managers and coach-change variables |
| `getspanel_football_adeen.ipynb` | The notebook that builds the data, starts the runs and makes the tables. GitHub shows it with all its outputs. |
| `run_isatpanel.R` | The R script every run executes in the background |

### `results/`

| File | Contents |
|---|---|
| `fesis_found.csv` | Every detected break (fesis step shift) across all runs: team, season, matchday, `coef` (size of the shift in xgd per match), the manager on that match, and `to_change` = matches from the nearest in-season coach change (0 = the new manager's first match, negative = break before the change, empty = no change that season) |
| `fesis_summary.csv` | One row per specification: number of runs, leagues, seasons, matches covered, breaks found |
| `hit_rates.csv` | Per specification: share of breaks exactly at or within ±3 matches of a coach change, and share of coach changes that were found |
| `timing.csv` | Breaks in team-seasons with a coach change, by distance to the change and direction (up = the team got better from that match on) |
| `reg_coach_on_fesis.csv` | Section 9.2: coach-change dummy regressed on the fesis dummy (linear probability model, standard errors clustered by team), one row per coefficient |
| `reg_fesis_on_coach.csv` | Section 9.4: the same regressions the other way round |
| `breaks.csv` | All breaks (fesis and iis impulses) of the runs in the current plan (section 8.2) |
| `gs_data_with_fesis.parquet` | The full panel plus one fesis dummy per specification (1 = break on this match, 0 = covered without a break, empty = not covered) |

A specification name like `fesis_2season_iis` means: runs covering two seasons each, with impulse
indicator saturation (`noiis` = without). `_step3` at the end means breaks were only tested at every
third match.

### `runs/`

Each run covers one league and one block of seasons and is named
`<league>_<seasons>[_iis][_stepK]`, for example `pl_2014_iis` (Premier League 2014/15, with IIS) or
`bundesliga_2014-2016` (three seasons in one run, without IIS). Every run has three files:

- `.csv`: exactly the data R was given
- `.rds`: the `isatpanel` result, readable only in R with getspanel
- `.log`: everything R printed, including the run time and any error. A run with a `.log` but no
  `.rds` is still running or has failed.

## I only want to look at the results

Browse the repository on GitHub:
https://github.com/benedikthuels4-alt/football-getspanel-files

CSV files are shown as tables. To get a single file, open it and click **Download raw file**; to
get everything, use **Code → Download ZIP**.

If the link shows a 404 page, you haven't been added to the repository yet. Ask the owner for an
invite and accept it from the email GitHub sends you.

Reading the files in Python:

```python
import pandas as pd
found = pd.read_csv("results/fesis_found.csv")
panel = pd.read_parquet("results/gs_data_with_fesis.parquet")
```

Reading a run in R:

```r
library(getspanel)
res <- readRDS("runs/pl_2014_iis.rds")
get_indicators(res)
plot(res)
```

## I want to stay up to date

A ZIP download is a snapshot. To get every update with one command, install Git
(on Windows: `winget install --id Git.Git -e`) and clone the repository once:

```powershell
git clone https://github.com/benedikthuels4-alt/football-getspanel-files.git
```

From then on, inside that folder:

```powershell
git pull
```

The first clone may open a browser window to log in to GitHub.

## I want to run the notebook myself

You need:

- **Windows.** Section 8 starts the R runs as Windows background processes.
- **Python 3.12 or newer** with
  `pip install rpy2 kagglehub pandas pyarrow pyfixest numpy seaborn matplotlib`
- **R** with `install.packages("getspanel")`
- **A clone of this repository**, not a ZIP download. The notebook pulls and pushes with Git and
  stops at cell 8.4b if its folder is not a Git repository.

Change the R path in the very first code cell
(`os.environ["R_HOME"] = r"C:\Program Files\R\R-4.4.3"`) to your own R installation, then run the
notebook from the top. The first run downloads two Kaggle datasets with `kagglehub`; that is slow
once and cached afterwards.

What the notebook does with GitHub:

- **The `PULL` cell (right after 8.4b)** pulls the newest runs before any run is started or read,
  so you don't recompute runs someone else already pushed. It skips itself while R runs are going,
  and stops if a file changed both on your PC and on GitHub.
- **Section 10** commits `runs/`, `data/` and `results/` and pushes them. It refuses while R runs
  are still going, because a run's `.rds` file is only complete once the run has finished.

## Rules if you push

To push you need to be added as a collaborator (ask the owner), and Git needs your name once, run
inside the folder:

```powershell
git config user.name "Your Name"
git config user.email "<your GitHub noreply address, see GitHub → Settings → Emails>"
```

Do your first push from a terminal (`git push` in the folder) so you can log in. After that the
notebook can push on its own.

1. **Only one person pushes the notebook.** Everyone else sets `INCLUDE_CODE = False` in section
   10. Two edited versions of the same `.ipynb` cannot be merged, and a botched merge leaves a
   notebook that won't open. If you want a change in the notebook, tell the person who owns it.
2. **Don't compute the same run as someone else.** Two different `.rds` files for the same run
   cannot be merged either. Agree on who runs which leagues and seasons, and let the `PULL` cell
   run before you start.
3. **Save the notebook (Ctrl+S) before running section 10.** Git pushes the file on disk, not what
   is open in the editor.
