"""Eval: does every user story in spec.md have an acceptance test?

Usage: python evals/eval_spec_coverage.py [--spec spec.md] [--tests acceptance/test_acceptance.py]
Exit code 0 = every "### Story N" has a matching `def test_storyN_...`; 1 = gaps.
This checks the agent's work against the spec without needing the app running.
"""
import argparse
import re
import sys

ap = argparse.ArgumentParser()
ap.add_argument("--spec", default="spec.md")
ap.add_argument("--tests", default="acceptance/test_acceptance.py")
args = ap.parse_args()

spec = open(args.spec).read()
tests = open(args.tests).read()
stories = sorted(set(int(n) for n in re.findall(r"^###\s+Story\s+(\d+)", spec, re.M)))
covered = set(int(n) for n in re.findall(r"def\s+test_story(\d+)_", tests))
missing = [n for n in stories if n not in covered]
extra = sorted(covered - set(stories))
print("stories in spec: %s" % stories)
print("stories with tests: %s" % sorted(covered))
if missing:
    print("FAIL missing tests for stories: %s" % missing)
if extra:
    print("NOTE tests without a story in the spec: %s" % extra)
if not stories:
    print("FAIL no '### Story N' headings found in the spec")
sys.exit(1 if (missing or not stories) else 0)
