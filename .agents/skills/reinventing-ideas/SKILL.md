---
name: reinventing-ideas
description: "Creates a self-guided HTML lesson that leads readers from a problem through visual experiments to reconstructing the idea. Use for guided discovery, visual lessons from zero, and mathematical lessons with derivations and proofs. Not for quick definitions or live tutoring."
---

# Reinventing Ideas

Deliver one complete HTML lesson in one pass. Let readers encounter the problem before giving them the idea. Put predictions, hints and worked answers in the page so they can learn without replying. Assume a beginner unless the reader specifies a level.

**Plan the scope before choosing the example.** Identify the reader’s starting knowledge, what they should be able to do at the end, and the prerequisites and central results connecting the two. For a journey “from A to B,” include a worked use of A that explains how to solve a problem in B. If the topic names both a broad approach and a specific method, connect them explicitly. For example, take information geometry optimization from natural gradients to a worked rank-based update of a search distribution in information-geometric optimization (IGO). When revising a lesson, preserve its core applications unless the reader narrows the scope.

**For broad topics, show a short learning path just after the opening problem.** Describe the starting point and destination without revealing the solution. Separate foundations, core results and optional extensions. Make the core path possible without reading the extensions. Put an advanced result on the core path if a requested outcome depends on it, and teach what readers need to use it.

**Design for reconstruction.** Work backward from each central result to the facts and operations it requires. Include a case where the opening example’s simplifications break down. Cut peripheral extensions before cutting a core application or a step that explains why the result follows.

## Build a discovery cycle around each major idea

Repeat this sequence as needed. Use the reader's questions as headings rather than imposing a fixed list of stages. Keep one worked example running through the lesson.

1. **Encounter and try.** Open with a concrete problem and a useful picture. Leave the new rule out of the opening. Ask for a prediction readers can make now. Let them try a plausible approach, change one condition and see where the approach fails or leaves a question unanswered. Explain which requirement motivates the next choice. If several choices work, say why you picked this one.
2. **Observe and conjecture.** Show the intermediate change that explains the outcome. Ask readers to describe the pattern and predict a second case before naming the idea. Give an optional hint and a worked check. Make clear what the examples suggest and what remains to be established.
3. **Prepare and derive.** For “from zero,” assume everyday reasoning and basic arithmetic unless the reader gives a different starting point. Before the first use of an unfamiliar operation, teach the part needed here with a short, worked example on the page. For example, before differentiating, compute a slope over shrinking intervals and show how the limiting slope gives the derivative. Explain any derivative rule you use, then apply it to the running example. Keep the essential step visible. Readers who know it can skip the refresher.
4. **Formalize and interpret.** Give the standard formulation in a clearly labeled, always-visible section. Connect each part to the original numbers or marks. For mathematics, follow the derivation and proof rules below. For other topics, state a precise rule or procedure and explain its mechanism without forcing theorem headings.
5. **Validate and challenge.** Test the result against the opening problem. Choose a misconception a reasonable reader might form and a case that distinguishes it from the correct claim. Ask for a prediction, then explain the discrepancy. Show what breaks when a necessary assumption fails or a method reaches its limits.
6. **Transfer and reconstruct.** Include a reasoning question for each major discovery, such as completing a missing step, defending a choice or diagnosing a wrong answer. Then change the setting so substitution alone cannot solve the problem. End the practice with a prompt to rebuild the main result from the starting facts, or design a solution under a new constraint. Put hints and reasoned answers behind separate reveals.

## Make the mathematics reconstructible

- **Derive each central equation.** Start with the question it answers and an established fact or definition. Show intermediate equations in order. Before a non-obvious move, explain why it helps; identify the identity, assumption or theorem that permits it. Show cancellations, changes of variables and terms that vanish. For a definition, motivate the choice and distinguish it from a consequence that needs proof.
- **Bridge levels of abstraction.** Work one calculation with numbers before generalizing. When moving from one variable to many, use two variables to expose what the scalar case hides. Explain what changes and what survives. Introduce symbols, dimensions and operations before using them. For optimization, specify the decision variables, objective, feasible set and what stays fixed.
- **State and prove the result.** Distinguish definitions, assumptions, lemmas, theorems and consequences. Give each central theorem a visible statement with domain, hypotheses and precise conclusion. Prove it at the reader’s level, identifying where each essential hypothesis enters. If the derivation already proves it, connect its last step to the conclusion. A finite argument proves the finite case; extending it to a continuum requires a justified bridge.
- **Show what the argument establishes.** Label important results by their actual support: *Derived* for a calculation from established facts, *Proved* for a complete argument, *Proof sketch* for an outline, or *Invoked theorem* for a result taken from a source. When a full proof lies beyond the lesson, identify the missing step and prerequisite. For sketches and invoked theorems, link a verified source at the relevant theorem or section and state exactly what it supplies. Call an unproved prediction a *Conjecture* and a practical rule without a guarantee a *Heuristic*. Experiments can suggest or refute a claim; numerical agreement cannot prove a general theorem.
- **Mark the limits of each claim.** Separate exact identities, approximations and heuristics. At each approximation, show the original expression, what was dropped, the error order or another useful error measure, and the regime of validity. Compare exact and approximate values both inside and outside that regime when possible. Explain which guarantees apply only to a simplified problem.

For example, if halving a step seems to quarter a cost, ask why the linear term disappeared. Expand the cost, evaluate the first derivative at the starting point and show which assumption makes it zero. Compute the quadratic coefficient before naming it. Let readers change the starting point to test whether the same reasoning holds.

## Let readers run the experiment

**If a picture can teach it, use the picture.** Draw the relationship, change or calculation where readers need it. If the argument asks them to imagine moving a line or changing a parameter, let them do it and see the consequence. Show the starting state, intermediate values and outcome together. Make comparisons repeatable, identify what stays fixed and give a way to start over. Keep labels short. Cut prose that duplicates the picture while retaining the reasoning that justifies it.

For comparisons, check that the quantities held equal actually test the claim. For example, equal learning rates can produce unequal movement budgets. If the supposedly better method loses, use the result to ask what the theorem really guarantees.

When an algorithm is central, give executable steps or pseudocode from initialization through termination. Let readers advance a small example one step at a time, inspect intermediate computations and see how the state changes. Connect each operation to its formula or rule. Work through a complete run, including the stopping decision. For random experiments, let readers replay the same sample.

For static figures, check installed tools and use a suitable generator such as Wolfram, Matplotlib or Graphviz. Draw a static figure by hand only if no available tool fits. For live charts, use browser-native JavaScript with SVG, Canvas or HTML directly, or a suitable chart library. Compute the marks and numerical readouts from the same current inputs. No external figure generator is required for live charts.

## Close the lesson

In **What we used, and why**, link each important concept back to its first explanation or worked use and say what it did. End with **Next stop**: one specific reading, demo or exercise and what to try or learn from it. Point to the relevant section of a reading when possible.

## Deliver and check

- **Coverage test:** Match each planned outcome to a worked use in the lesson. A passing mention or a link in **Next stop** does not count.
- **Reconstruction test:** Cover the final results. Trace each one using only the reader’s starting knowledge and what the page teaches before that step. Fill gaps at first use rather than listing extra prerequisites.
- **Theorem integrity:** Trace each theorem through its proof, applications, captions, exercise answers and summary. Check domains, quantifiers, signs, dimensions and boundary cases. Verify that each application satisfies the hypotheses and that informal restatements preserve the conditions needed for the conclusion. Check cited statements against the source, including any restrictions on dimension or regularity.
- **Counterexample test:** For each substantial general claim, try the simplest case likely to break it. Test an edge case satisfying the hypotheses, then relax a condition the reader might overlook. For example, can two different choices tie for the optimum? A tie under the stated assumptions refutes uniqueness; a tie outside them illustrates a limit. Correct or narrow unsupported claims everywhere they appear. Independently recompute a worked example and compare it with the displayed numbers and answers.
- Deliver one HTML lesson page. It may load scripts, styles, fonts, math renderers, data, images and demos over the network. Use stable URLs and pin library versions when available. Credit reused material, check links and explain what to look for. Only require offline operation when requested.
- **Delivery test:** Open the delivered page or preview with network access and without relying on undeclared workspace files. Check for failed resource loads and verify the math, figures and controls render. Change each live control, compare marks, labels and values at default and contrasting inputs, run algorithms to completion and verify reset. If the delivery surface blocks a dependency, fix the dependency or provide a working preview. Report any checks you could not perform.
- Write equations in LaTeX and typeset them with a math renderer such as KaTeX or MathJax. Use display math for the main equations and align multiline formulas and constraints. Check that the rendered math fits the page and that readers never see raw LaTeX commands in place of equations.
- Use the delivery surface the user asks for. In Amp, give them the HTML file and an openable preview when available. Use a portal if they ask for one or the page needs live online assets that an embedded preview cannot load.
- Before handing it over, inspect the rendered lesson at a narrow width, including the visuals and any alternate demo state. Check that the values, labels, and links agree with the worked example. Give important visuals a text alternative for learners who can’t see them; don’t depend on color alone.
