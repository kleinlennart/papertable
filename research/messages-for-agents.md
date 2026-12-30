# Error messages and warnings for AI agents

How should an R package write its messages, now that agents read them too? Researched on December 30, 2026, for the hints of `reg_table()`.

**Short answer:** say what is wrong, where, and what exactly to do next. Agents follow a message literally, so a wrong or vague next step is worse than none.

There is no standard. The [tidyverse guide to error messages](https://style.tidyverse.org/errors.html) doesn't mention agents, and no guide from Posit was found. Most guides are about command-line tools, not libraries.

## What was measured

| Source | Setup | Result |
| --- | --- | --- |
| [MCP Error Messages Written for Developers Hurt the Most Capable Agents Most](https://arxiv.org/abs/2609.35381), Xu and Wu, September 2026 | 5 OpenAI models, 168 scenarios, agents without a terminal | See below |
| [Type-Error Ablation and AI Coding Agents](https://arxiv.org/html/2606.01522v2), June 2026 | 2 models, 60 broken programs in a small teaching language | More detail helps, above all the location. The stronger model was near its ceiling. "A very preliminary investigation", say the authors |
| [From LLMs to Agents in Programming](https://arxiv.org/html/2601.12146v2), January 2026 | 16 models, 699 tasks in C | Errors whose messages name the line or the symbol are fixed most often. Several errors at once are harder |
| [Benchmark of a command-line tool](https://dev.to/sagasa/how-to-design-a-cli-for-ai-coding-agents-lessons-from-6654-events-and-288-benchmark-trials-2g3j), December 2026 | 288 runs, by the author of the tool | Agents act on warnings: with a warning about a small margin, all 36 runs kept the margin, without it none did. A blog post that changed several things at once |

From Xu and Wu, the share of tasks that recovered (mean of five models):

| Problem | Message | Recovered |
| --- | --- | --- |
| Expired login | only the cause | 82% |
| | cause, and a command the agent can't run | 45% |
| | cause, and the tool that repairs it | 84% |
| Rate limit | "Wait before retrying." | 6% |
| | "Wait a few seconds and call *tool* again" | 88% |

- The loss from the wrong step was largest for the newest large model: 69 points, compared with 18 for the oldest.
- If the mistake is in the agent's own call, such as a wrong unit, the wording made little difference (within four points).
- The agents had no terminal. A coding agent has one, so the numbers don't carry over directly to an R package.

## What guides recommend

- Give "specific and actionable improvements", not "opaque error codes or tracebacks" ([Anthropic](https://www.anthropic.com/engineering/writing-tools-for-agents), September 2025).
- List the valid values, and what was given instead ([Trevin Chow](https://trevinsays.com/p/10-principles-for-agent-native-clis), May 2026).
- One problem per message, and no success signal after an error. No color codes in logs ([Martin Monperrus](https://www.monperrus.net/martin/agent-native-cli-design), October 2026).
- Say what not to do, because agents take the easiest fix. Test a message by giving it to an agent ([Adaptive Enforcement Lab](https://adaptive-enforcement-lab.com/blog/2025/12/07/cli-ux-patterns-for-ai-agents/), December 2025).
- Don't address agents in the messages of a library ([Understanding Data](https://understandingdata.com/posts/throw-errors-as-agent-trajectory-corrections/)). [Some rules](https://gist.github.com/grayodesa/eb5b2246501dd494b05010dcb96ac13c) against prompt injection also make agents distrust instructions in the output of tools.

## In R

- testthat 3.3.2 recognizes agents by the environment variables `AGENT`, `CLAUDECODE`, `GEMINI_CLI`, and `CURSOR_AGENT`, and gives them its own reporter.
- The command-line tool of btw prints plain Markdown when its output is piped.

## Rules for papertable

1. Cause first, then the fix as code.
2. The same message for people and agents.
3. A choice about the analysis stays open. The message lists the options and doesn't fill one in, because an agent would paste it.
4. A placeholder is not valid R code, so code that nobody filled in stops. `fct_recode(x, "..." = "SA", "..." = "N")` runs, and merges both levels into one called "...".
5. While a document renders, a message names the chunk it comes from.

The hints in `R/hints.R` follow these rules.

## How well this was checked

The paper by Xu and Wu was read in full. The other papers and guides were read through summaries made by a language model, and the rules against prompt injection only in search results. Check them at the source before quoting them.
