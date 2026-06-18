# jenner-check

This directory was added by a pull request from [Jenner](https://jenneranalytics.com),
a SAS-compatible engine that runs SAS code. Each `tNNN_*` subdirectory is a
small, self-contained SAS bundle adapted from
`SNF_Discontinuity_Data_Set_Creation_Public_Use.sas` in this repository. Because
the underlying CMS MedPAR and Denominator files are restricted, each bundle
ships a tiny mock table with the same column shape the original step reads, so
the bundle runs end-to-end while exercising your actual transformation logic.

## What's in here

```
jenner-check/
├── README.md            # this file
├── run_jenner.sh        # mac/linux runner (curl)
├── run_jenner.bat       # windows runner
├── run_jenner.sas       # SAS-side runner
├── t001_first_stay_per_bene/        # PROC SORT + first.bene_id cohort step
├── t002_part_a_eligibility_array/   # 60-month BUYIN array enrollment flag
├── t003_death_date_coalesce_merge/  # BY-merge + cascading death-date coalesce
├── t004_snf_break_self_join/        # PROC SQL self-join, 30-day resume window
├── t005_ltc_max_groupby_join/       # PROC SQL group-by max + labeled left join
└── t006_freq_ltc_nh_indicators/     # PROC FREQ on the LTC / NH indicators
```

Each bundle contains:

```
tNNN_*/
├── script.sas       # the adapted SAS under test (your logic, mock input)
├── autoexec.sas     # options obs=100;
├── expected.json    # the stable fields a passing run pins
├── expected/        # a human-readable snapshot of the captured run
│   ├── log.txt
│   ├── output.txt
│   └── files.md     # links to artifacts/datasets from the captured run
└── meta.json        # which source file/commit the bundle came from
```

## How to run it

From inside `jenner-check/`:

```bash
./run_jenner.sh --all                        # run every bundle
./run_jenner.sh t001_first_stay_per_bene     # run one
```

On Windows use `run_jenner.bat`, or run the bundles in a hosted workspace at
[jenneranalytics.com](https://jenneranalytics.com).
