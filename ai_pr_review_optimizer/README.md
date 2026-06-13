# AI PR Review Optimizer
Run an LLM AI PR reviewer, from your machine, against a real GitHub PR.

By running reviews locally, you can dial in effective review instructions, without wasting time
deploying updated workflows to your GitHub repository.

## Configuration
Currently this CLI app uses Gemini, which requires an API key from AI Studio.

Obtain an API key and then export it as an environment variable:

    export GEMINI_PR_REVIEW_KEY="..."

## Dependencies
This script uses the GitHub CLI. If you don't already have it, install it:

    brew install gh

You will also need to authenticate with the GitHub CLI so it can access your repositories:

    gh auth login

## How to Use
Run a review, given a GitHub PR URL:

    dart review_agent --url https://github.com/<my-org>/<my-repo>/pull/<pr-number>

Run a review, given a repository and a PR number:

    dart review_agent --repo <my-org>/<my-repo> --pr <pr-number>

## Review Instructions
Place your LLM PR review instructions in `skills/ai_review_prompt.md`.
