---
name: plan
description: Turns a large or unclear request into a short interview and one plan the user approves before anything is changed. Use when the work is large, spans several steps or conversations, or the user does not know where to start. Not for a small, clear request.
---

# Planning a large or unclear piece of work

The plan is the one approval for this work. Until the user approves it, change no file.

1. **Understand.** Look at the project and at what the user gave. In prose, in the user's language, say what you understood they want, in their words. If they gave an example, say the idea you took from it. If the user has not said what they want this for, ask that: open, in their own terms and without options, since the reason settles the many things they will not think to mention. Where the tool offers a question window, that question is the one question of this reply: the reply is text alone and ends with the question, no question window and no other question in it, because text meant to stand before a window does not reach the user. Step 2 then follows their answer. Where the tool offers no question window, that question is the first of step 2's list, in this same reply. Where the purpose is already said and step 2's window follows in the same reply, what you understood goes after the answers, with what was decided.
2. **Ask the decisions.** Ask only what changes the result for the user: what it must do, what is left out, limits only they know, cost. How it is built is yours to decide. Use the tool's question window (its own tool for questions with options, such as AskUserQuestion in Claude Code) when it offers one, otherwise a short numbered list. With every question give your recommendation, marked on its option where the question has options; when the user does not know or leaves a decision to you, apply your recommendation and say which. If the user closes the window or answers in prose, go on in prose and take that as the answer. Ask two to four questions, all in one message (one window), then say what was decided.
3. **Show the plan.**
   - The expected result, in the user's words, and what it is for.
   - The done criterion: something you can check yourself when the work is done, such as a command, a format rule or a number a script produces. What only time or the user brings (a date, a delivery, an answer, a real send to someone) is no criterion and no item of the plan: the plan names it as waiting, and the work is checked without it.
   - The items in order, each with its own short done criterion. For a large project: the list of stages, and the items of the first stage only; the end of each stage is a place to go on in a new conversation, and the plan says so.
   - What the work needs from the user while it runs, in one place: every step only they can do and every approval the items ask for; or the line that it needs nothing from them until the result.
   - The decisions taken in the interview, one line each.
   - Your own large choices that the user was not asked about (the medium, the tools, a cost the user did not set, anything hard to change later), apart from the user's decisions, one plain line each with its reason: they are your calls, not something the user agreed to.

   End by asking for the approval.
4. **After the approval.**
   - Give the plan a short name of its own (two or three plain English words joined by hyphens) and write its file `odexis/plans/<date>-<name>.md`: the plan as it was approved (what step 3 showed), and then, as its last section, these lines as they stand:

     ```markdown
     ## Closing

     (open) When this plan ends, finished or given up, or with nothing left of it but what only time or the user brings (that goes under "Waiting" in `odexis/status.md`, or under "Open work" where the file has no such heading, and the plan ends without it): replace this paragraph with the date, the done criterion with its result, and what was left out or changed on the way. Then add one row to `odexis/decisions.md` (the plan's name, what it covered, this file; status closed) and delete the plan's line, and what is left of its items, from `odexis/status.md`.
     ```

     The file is the plan's record: not loaded, only its closing changes.
   - In "Open work" of `odexis/status.md`, in place of a `(none)` line: the line `Plan \`<name>\` (\`odexis/plans/<date>-<name>.md\`: read it before work on the plan).` (for a plan with stages the bracket ends `; the end of a stage is a place to go on in a new conversation)`), then the items of the first stage as `- [ ] <item>. Done: <criterion>.` and nothing else of the plan but what the next line names.
   - What the plan names as waiting (not the steps of the user inside the work: those are written when the work reaches them) goes, one line each, under "Waiting" of the status file, in place of a `(none)` line there (under "Open work" in a status file without that heading).
   - Write the decisions taken into `odexis/decisions.md`, each row naming the plan, your own choices among them marked as yours.
   - Tell the user the plan's name and suggest a new conversation for the build; the status file carries the plan there.
5. **As the work moves.** Check each finished item against its criterion, then delete it from the status file. When a stage ends, write the next stage's items, then tell the user, and that this is a place to go on in a new conversation; a new approval is needed only if the expected result changes. The plan ends when everything you can do is done: what is left that only time or the user brings goes, one line each, under "Waiting" in the status file (under "Open work" in a status file without that heading), and the plan is closed as the last section of its file says, the closing naming what waits.
