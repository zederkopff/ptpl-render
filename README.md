# ptpl-render

Render prompt templates for cron jobs with envsubst-style placeholders.
Reads a template from a file or stdin, expands `$VAR` and `${VAR}` from the
environment, and writes the result to stdout or a file.

## Quick start

```sh
git clone https://github.com/zederkopff/ptpl-render.git
cd ptpl-render
JOB_NAME=nightly SCHEDULE='0 3 * * *' LOG_DIR=/var/log/cron OWNER=ops KEEP_DAYS=7 bin/ptpl -f examples/cron-prompt.tmpl
```

No dependencies beyond bash and coreutils.

## Flags

| Flag | Argument | Default | Purpose |
| --- | --- | --- | --- |
| `-f`, `--file` | path | stdin | Template file |
| `-o`, `--output` | path | stdout | Write rendered text |
| `-s`, `--strict` | none | off | Fail on unset variables |
| `-k`, `--keep` | none | on | Leave unset placeholders intact |
| `-h`, `--help` | none | | Show usage |
| `-V`, `--version` | none | | Print version |

`--strict` wins over `--keep`. Empty variables are set variables and render as
empty text.

## Exit codes

| Code | Meaning |
| --- | --- |
| 0 | Rendered successfully |
| 1 | Unset variable in strict mode, or I/O error |
| 2 | Bad usage |

## Sample

Template:

```text
Job ${JOB_NAME} runs at ${SCHEDULE}.
Owner: $OWNER
Log root: ${LOG_DIR}
Tail ${LOG_DIR}/cron.log for $JOB_NAME.
Summarize failures from the last ${KEEP_DAYS} days.
```

Run:

```sh
JOB_NAME=nightly SCHEDULE='0 3 * * *' LOG_DIR=/var/log/cron OWNER=ops KEEP_DAYS=7 bin/ptpl -f examples/cron-prompt.tmpl
```

Output:

```text
Job nightly runs at 0 3 * * *.
Owner: ops
Log root: /var/log/cron
Tail /var/log/cron/cron.log for nightly.
Summarize failures from the last 7 days.
```

## Tests

```sh
bash tests/run.bash
```

Tests cover braced and bare placeholders, keep mode, strict mode, empty
variables, stdin, and output files.
