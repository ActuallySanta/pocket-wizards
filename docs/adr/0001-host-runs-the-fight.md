# The host's phone runs the online fight

In an online fight, the host's phone simulates everything. The guest sends which card it cast and shows the results it gets back. This keeps one fight loop for both offline and online play, and two phones can't disagree about a collision. The alternative, both phones simulating the same fight in step, needs physics that gives identical results on every device.

## Consequences

- The host has no lag and the guest does.
- The host could cheat. That's accepted, because fights are between people who share a join code.
- If the host leaves, the fight ends.
