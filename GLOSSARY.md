# Coolify Mobile

A mobile client for a self-hosted Coolify instance: it reads and changes what the instance manages through Coolify's API.

## Language

### What Coolify manages

**Server**:
A machine Coolify connects to over SSH and deploys onto. A **Server** is not a **Resource**.
_Avoid_: host, node, machine

**Resource**:
Something Coolify runs on a **Server**: an application, a database or a service.
_Avoid_: app (for all three), deployment, workload

### The instance

**Connection**:
The link from the app to one Coolify instance: the saved address and API token, and the one shared client that talks to it. Pages get it from the **Coolify scope** above them; tests put a fixed one there.
_Avoid_: session, API client (a page never builds one)

**Token permission**:
What Coolify lets the API token of the **Connection** do, under Coolify's names such as `deploy` or `read:sensitive`. An instance may not tell; then every permission counts as granted.
_Avoid_: ability, right, scope (that is a limit to some projects)

**Locked**:
Visible but not usable, because the API token lacks a **Token permission**. What the instance itself is too old for is left out instead.
_Avoid_: disabled, hidden

### Editing

**Draft**:
The unsaved edits to one **Server** or **Resource**, next to the values the instance last reported.
_Avoid_: form state, dirty values, pending changes

**Change set**:
What a **Draft** sends to the instance when it is saved: only what was edited, or for a new **Server** or **Resource** everything that was filled in.
_Avoid_: payload, body, patch

**Unread save**:
A save the instance accepted, after which what it has now could not be read. It counts as saved: the **Draft** takes what was sent for what the instance has.
_Avoid_: failed save, partial save
