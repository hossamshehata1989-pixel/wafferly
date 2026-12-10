# Wafferly — Documentation Workflow Decisions
**Date:** 2026-12-10  
**Scope:** Decisions made in this conversation only.

## 1. Objective

Maintain continuity across AI agents and contributors by recording important Wafferly decisions and implementation progress, so a new agent can understand what has already been decided, implemented, verified, and left open without repeating completed discussions or work.

This is **not** a generic whole-project status document and is **not** a set of separate status files for individual AI agents.

## 2. Documentation Location

The owner explicitly confirmed that this documentation work must continue within the existing:

`docs/implementation/`

Do not move this record system to the repository root or create a parallel documentation structure elsewhere.

Continue using the existing implementation documentation organization and conventions shown in the project. Do not reorganize existing files as part of this decision.

## 3. Recording Principles

For each important project area or workstream, the record should make it possible to identify:

- Decisions taken and whether the owner approved them.
- What has actually been implemented.
- What has been verified, including the available evidence or report.
- The latest confirmed implementation state.
- Open questions, blockers, and work not yet completed.
- The next concrete action.
- Links or paths to the detailed source documents and evidence.

The record must distinguish clearly between:
- proposed, discussed, and owner-approved decisions;
- planned, in-progress, and completed implementation;
- claimed completion and independently verified completion.

Detailed ADRs, implementation documents, test reports, and evidence remain the detailed sources. The continuity record should summarize and point to them rather than copy their full contents or create competing authority.

## 4. Agent Handoff Expectation

Any agent starting work on an important Wafferly area should first consult the relevant decision and implementation history in `docs/implementation/` and its referenced source documents.

After completing meaningful work, the agent should update the relevant existing record or add the necessary dated implementation record in the same directory. Updates must preserve prior decisions and history, and must not silently reopen an owner-approved decision.

No agent-specific duplicate status files are required.

## 5. Explicit Clarifications from the Owner

- The goal is to preserve decisions and implementation progress by important project area, not to describe the entire project in one generic status report.
- The existing `docs/implementation/` location and organization must be retained.
- Do not perform a broad review of the directory or its documents as part of this session record request.
- Record only what was established in this conversation. Do not infer or add technical decisions from other discussions.

## 6. Session Outcome

This conversation established the documentation workflow and agent-continuity expectations only.

No Wafferly code, database schema, migration, product-domain implementation, or technical architecture decision was changed or approved in this conversation.
