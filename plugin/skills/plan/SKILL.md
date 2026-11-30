---
name: plan
description: Turns a large or unclear request into a short interview and one plan the user approves before anything is changed. Use when the work is large, spans several steps or conversations, or the user does not know where to start. Not for a small, clear request.
---

# Planning a large or unclear piece of work

The plan is the one approval for this work. Until the user approves it, change no file.

1. **Understand.** Look at the project and at what the user gave. In prose, in the user's language, say what you understood they want, in their words. If they gave an example, say the idea you took from it.
2. **Ask the decisions.** If the user has not said what they want this for, that is the first question, open, in their own terms and without options: the reason settles the many things they will not think to mention. In the same message, ask only what changes the result for the user: what it must do, what is left out, limits only they know, cost. How it is built is yours to decide. Use the tool's question window (its own tool for questions with options, such as AskUserQuestion in Claude Code) when it offers one, otherwise a short numbered list. With every question give your recommendation, marked on its option where the question has options; when the user does not know or leaves a decision to you, apply your recommendation and say which. If the user closes the window or answers in prose, go on in prose and take that as the answer. Ask two to four questions, then say what was decided.
3. **Show the plan.**
   - The expected result, in the user's words, and what it is for.
   - The done criterion: something that can be checked, such as a command, a format rule or a number a script produces.
   - The items in order, each with its own short done criterion. For a large project: the list of stages, and the items of the first stage only.
   - The decisions taken in the interview, one line each.
   - Your own large choices that the user was not asked about (the medium, the tools, a cost the user did not set, anything hard to change later), apart from the user's decisions, one plain line each with its reason: they are your calls, not something the user agreed to.

   End by asking for the approval.
4. **After the approval.**
   - Give the plan a short name of its own (two or three plain English words joined by hyphens) and write its file `odexis/plans/<date>-<name>.md`: the plan as it was approved (what step 3 showed), and then, as its last section, these lines as they stand:

     ```markdown
     ## Closing

     (open) When this plan ends, finished or given up: replace this paragraph with the date, the done criterion with its result, and what was left out or changed on the way. Then add one row to `odexis/decisions.md` (the plan's name, what it covered, this file; status closed) and delete the plan's line, and what is left of its items, from `odexis/status.md`.
     ```

     The file is the plan's record. It is not loaded, and only its closing changes as the work moves.
   - In "Open work" of `odexis/status.md`, in place of a `(none)` line: the line `Plan \`<name>\` (\`odexis/plans/<date>-<name>.md\`: read it before work on the plan).`, then the items of the first stage as `- [ ] <item>. Done: <criterion>.` and nothing else of the plan.
   - Write the decisions taken into `odexis/decisions.md`, each row naming the plan, your own choices among them marked as yours.
   - Suggest a new conversation for the build; the status file carries the plan there.
5. **As the work moves.** Check each finished item against its criterion, then delete it from the status file. When a stage ends, write the next stage's items and tell the user; a new approval is needed only if the expected result changes. When the plan ends, close it as the last section of its file says.
