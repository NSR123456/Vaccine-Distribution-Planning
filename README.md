# Vaccine Distribution Planning (PDDL)

Automated planning model and solver output for vaccine distribution using PDDL.

## Repository Structure

- `domain.pddl` — PDDL domain definition (types, predicates, and actions).
- `problem.pddl` — PDDL problem instance (initial state, objects, and goals).
- `sas_plan` — Generated plan output from the planner.
- `results/` — Solver logs, metrics, or experiment outputs.

## Usage

Run your PDDL planner against `domain.pddl` and `problem.pddl` from this directory (example using Fast Downward):

```bash
fast-downward domain.pddl problem.pddl
