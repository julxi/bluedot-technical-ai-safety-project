# SUMMARY: vast.ai GPU launcher `ic-vast` (port of the SPD repo's `spd-vast`)

**Last updated:** 26-12-14 (sync: code is committed; `gpu_up.sh` worked on a real rental 26-11-22; watchdog restart fix verified in later topics; early container restarts still crash `ic-serve up`; `ic-serve` superseded `gpu_up.sh`; Next rewritten; backlinks added)

Julian asked to set up vast.ai GPU rentals here the way his other project, `/home/jx/projects/targeted-parameter-decomposition` ("the SPD repo"), does them, adopt the relevant part of that repo's `docs/CODING.md`, and ask many questions first. The questions, Julian's `C:` answers and the plan are in the LOG.

## What exists (committed, first in b387452)

- **Code: package `src/ic_eval/vast/`** since the host-selection topic rebuilt it (`vast.py` was split into modules; usage in `cli.py`). Command `uv run ic-vast`:
  - `ic-vast offers` lists matching offers and rents nothing.
  - `ic-vast rent [--script x.sh] [--config h200] [--timer 2h|off] [--offer_id N] [--dry_run]` rents and prepares a machine, and with `--script` runs that repo script on it.
  - `ic-vast timer [2h|90m|off]` shows or changes the self-destruct timer.
  - `ic-vast destroy` destroys the instance and records the session's end (added by the host-selection topic).
  - `ic-vast sync [--allow_delete]` uploads the working tree again to a running instance (same fetch + rsync as `rent`; HEAD must be pushed). Added 26-11-21 at Julian's request, after a script written post-rent was missing on the instance. Because the rsync uses `--delete`, a dry run comes first: if any file on the instance not covered by its `.gitignore` would be deleted, it stops and lists the paths unless `--allow_delete` is given. Edits made on the instance to files we also have are overwritten without a check; running processes are unaffected. [verified: live on instance 61848825, 26-11-21, both the clean sync and the stop on a probe file; `--allow_delete` not run live]
  - Ported from the SPD launcher: the offer search, walking down unavailable offers, boot and ssh timeouts, the destroy-output check, and code sync (GitHub clone plus rsync of the working tree; HEAD must be pushed). The host blacklist was first ported, then replaced by the rental history and host model of `convos/julian/26-11-18_vast_host_selection_SUMMARY.md`.
  - Dropped for now [decided: Julian's answers]: WandB, `uv sync` on the instance, the run/detached modes, forwarding secrets. (A sync mode was dropped too, then added on 26-11-21 as `ic-vast sync`, see above.) Switching checkpoints on a running instance (question B4) Julian deferred; it later came as `ic-serve switch` (course-exercises topic), which also sends an `HF_TOKEN` over ssh.
- **Configs**, now in `src/ic_eval/vast/configs/` (filters since loosened, see the host-selection topic):
  - `48gb.yaml` (default; sized for Olmo 3 7B): one of nine 44-48 GB card types, under $1.20/h, 80 GB disk, 3 h timer.
  - `h200.yaml` (sized for Olmo 3 32B): H200, under $7/h, 200 GB disk, 2 h timer.
  - Named by hardware, not by model [decided: Julian, chat 26-11-18, transcribed in the LOG]; first named `7b`/`32b`.
  - Both use `vastai/vllm:v0.34.0-cuda-13.0`, with vLLM preinstalled [decided: B3]. The pinned tag records the vLLM version, so vLLM stays out of `pyproject.toml`.
- **Self-destruct timer** [decided: Julian's feature request]:
  - A Python watchdog on the instance destroys the instance once the deadline in `/root/self_destruct/destroy_at` has passed.
  - It uses vast.ai's per-instance key `CONTAINER_API_KEY`, which can only start, stop or destroy that instance, so no account key goes to the machine.
  - Before arming, the launcher checks that the key works and that the instance's `CONTAINER_ID` equals the rented id. Any failure before then destroys the instance from the laptop.
  - The summary shows $/h including disk, the deadline, and the cost until the deadline.
- **ssh alias `bluedot-vast`** (file `~/.ssh/config.d/bluedot-vast.conf`), separate from the SPD launcher's `vastai` [decided: D1].
- **`pyproject.toml`:** `[project.scripts]`, a `uv_build` `[build-system]` with `module-name = "ic_eval"`, and the dependencies fire, pydantic, pyyaml, python-dotenv.
- **`docs/CODING.md`** §*Rented vast.ai GPUs*:
  - Secrets go only over ssh stdin, never via `vastai create --env`, command lines, git or logs, unless Julian authorises otherwise [decided: E1].
  - The SPD repo's job rules: power limit, login shell, detaching with `ssh -n -f`, `pkill` with a bracket pattern, comparing wall times only on one machine, CPU quota [decided: F1].
- `scratch/` (gitignored) holds `vast_test_slow_hosts.txt`, the test's own skip list of slow hosts. The repo blacklist stays empty, per Julian.

## Test results (26-11-18)

- [verified: launcher log] An A40 in Belgium went from rented to ready in 6.5 min. The first host (L40, Vietnam) was still pulling the 10.86 GB image after 11.5 min. It was aborted and destroyed by hand, per Julian's request to weed out slow hosts aggressively.
- [verified: inspection] The bare `vastai/vllm` image starts no vLLM server. It has vLLM 0.34.0, Python 3.12.3, `uv`, `vastai`, git and rsync. `CONTAINER_ID` and `CONTAINER_API_KEY` are visible only in PID 1's environment, not in ssh sessions.
- [verified: one test] `ic-vast timer` show, off, and `2m` all work. The instance destroyed itself within 40 s of the deadline.
- The container restarted on its own 27 s after it was ready, and that killed the watchdog. Cause unknown. **Fix:** the watchdog is now also started from `/root/onstart.sh`, which vast.ai runs on every container start. [verified later: after a forced `vastai reboot instance` the appended onstart line survived and ran (`convos/julian/26-11-18_vast_host_selection_SUMMARY.md`); on a host-triggered early restart 26-11-28 the watchdog came back via `onstart.sh` (FEEDBACK.md entry of 26-11-28, single observation)]
- Both test rentals cost about $0.20-0.25 [assumed: from durations].

## One-command GPU session (26-11-22)

- **Leftover instance record:** `ic-vast rent` checks `scratch/vast_current_instance.json` against vast.ai. If the instance is gone (destroyed in the vast.ai console, by its timer or host), it records an `End` with reason `gone` in `rentals.jsonl`, deletes the file and rents. If the instance still exists in any status, it refuses until `ic-vast destroy`. Added at Julian's request so console destroys need no manual cleanup. [verified: unit tests; `show_instance` on a destroyed instance returns None, live 26-11-22] LOG entry *rent forgets an instance destroyed in the console*.
- `bash scripts/laptop/gpu_up.sh [rent options]`: rent refuses while the last instance still exists (see above), rents with `--script scripts/vm/serve_vllm.sh`, opens the 8000 tunnel, waits for `/health` (stops early if the serve script exits). End with `uv run ic-vast destroy`. LOG entry *scripts/gpu_up.sh*.
  - [verified: Julian's rental 26-11-22, instance 62031213] It works: vLLM took about 5 min 40 s to start (287 s of it downloading the 13.59 GiB of weights; the first start on 26-11-21 took 2 min 40 s), then `/health` answered through the tunnel. Weights are downloaded fresh in every new container. LOG entry *gpu_up.sh looked hung: slow weight download*.
  - Later `gpu_up.sh` got `--script_args` (model, revision, parser, context length for `serve_vllm.sh`), and `ic-serve` (rent, serve, tunnel, served-name check in one command) replaced it as the main path; it stays as fallback. Both in `convos/julian/26-11-22_bluedot_course_exercises_SUMMARY.md`.
- Scripts are split into `scripts/laptop/` and `scripts/vm/` at Julian's request (chat, transcribed in the LOG); the convention is in `docs/CODING.md` §Rented vast.ai GPUs.

## Open

- The earlier "next" items are done: the code is committed, the onstart fix is verified, and `scripts/vm/serve_vllm.sh` serves vLLM for Inspect through the tunnel.
- **Early container restarts** (about 20 s after boot) still happen and crash `ic-serve up` mid-setup (two rentals on 26-11-28, `convos/julian/26-11-27_behavioural_eval_LOG.md`). Recovery by hand: `ic-vast sync`, then `ic-serve switch`. A suggested fix (wait out the restart, retry an ssh step on exit 255) is in FEEDBACK.md; not implemented.
- `ic-vast sync --allow_delete` has not been run live.

- LOG: `convos/julian/26-11-18_vast_gpu_runner_LOG.md` (entries *reference launcher survey and questions before implementing*, *implementation plan after Julian's answers*, *launcher implemented; free checks; before the test rental*, *test rentals: launcher works, …*)
- See also: `convos/julian/26-11-18_vast_host_selection_SUMMARY.md` — replaced the blacklist with a Bayesian host model, four renting modes, speed-based abort with automatic re-rent, probes, and a testing setup.
- See also: `convos/julian/26-11-18_local_olmo_inspect_SUMMARY.md` — the vLLM-vs-llama.cpp answer that motivated the move to a rented GPU; its LOG also holds the first `serve_vllm.sh` start on the A6000.
- See also: `convos/julian/26-11-16_rlvr_instrumental_convergence_SUMMARY.md` — hosting and price analysis, GPU sizing for the 7B and 32B models.
- See also: `convos/julian/26-11-22_bluedot_course_exercises_SUMMARY.md` — `ic-serve`, built on `ic-vast`, replaced `gpu_up.sh` as the way to rent, serve and tunnel; `gpu_up.sh --script_args` added there.
- See also: `convos/julian/26-11-21_instrumental_eval_harness_SUMMARY.md` — first real use of `gpu_up.sh` and the served vLLM (throughput sweep on the A6000).
- See also: `convos/julian/26-11-23_run_fixes_SUMMARY.md` — fixed the remote launch command (`build_script_command`, `ssh_detached` in `src/ic_eval/vast/remote.py`) whose `mkdir … && setsid nohup … &` form kept `ic-serve up` from returning.
