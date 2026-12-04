---
name: strix-report
description: Produce a concise Russian security report from validated Strix findings, clearly separating confirmed problems, rejected hypotheses and coverage gaps.
---

# Strix Report

Use these rules during the final reporting stage of the scan.

1. Report only findings that were validated against the source or with a safe proof of concept.
2. For every finding include:
   - severity and a short Russian title;
   - relative file path and exact line;
   - what input an attacker controls;
   - how it reaches the dangerous operation;
   - practical impact;
   - existing protection and why it is insufficient;
   - PoC in curl format;
   - piece of code;
   - a clear remediation.
3. Write in simple Russian. Explain what was suspected, what the code actually does and why the final verdict follows.
4. Do not include API keys, passwords, session values or user-specific absolute paths.
5. Do not turn a hypothesis into a vulnerability. Record rejected candidates as false positives and unfinished areas as coverage gaps.
6. If the scan is interrupted or limited, state that clearly. Zero findings from an incomplete run is not proof that the application is secure.
7. Keep this AI result separate from the mandatory Semgrep and Bandit tables.
