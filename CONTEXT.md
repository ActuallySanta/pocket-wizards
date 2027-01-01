# Pocket Wizards

A phone-first, real-time 1v1 game where two wizards fight with spells they built themselves.

## Language

### Spells

**Spell**:
One base plus any number of components, named and saved by a player.
_Avoid_: Card (a card is only how a spell is shown on screen)

**Base**:
The kind of thing a spell puts on the battlefield, such as a Ball or a Wall. Every spell has exactly one.
_Avoid_: Spell type, base spell

**Component**:
An addition to a spell that changes its numbers, its size, its lanes or its behavior. A spell can hold the same component more than once.
_Avoid_: Effect, upgrade, modifier

**Drawback**:
A component that makes a spell worse in one way and lowers its cost, such as Slow or Fragile.
_Avoid_: Debuff, weakness, negative component

**Cost**:
The mana needed to cast a spell once: its base and components added together.
_Avoid_: Price, value

**Subspell**:
The spell a Spawner releases. It's chosen when the Spawner is built, and its cost is added to the Spawner's.
_Avoid_: Child spell, minion

### Decks

**Deck**:
A named list of spells a player takes into a fight. Each copy of a spell is its own entry.
_Avoid_: Loadout, hand

**Deck cost**:
The costs of every entry in a deck added together, copies included.
_Avoid_: Deck mana

**Active deck**:
The deck a player has chosen to fight with. It must be chosen before joining a lobby.
_Avoid_: Selected deck, equipped deck

### Fights

**Mana**:
What a wizard spends to cast during a fight. It refills over time.
_Avoid_: Energy, elixir, deck limit

**Lane**:
One of the three horizontal paths between the wizards: high, middle and low. A spell can cover more than one, and its lanes are fixed when it's built.
_Avoid_: Row, height

**Game mode**:
A preset that sets the highest deck cost and the fewest entries a deck may have in a fight.
_Avoid_: Ruleset, format

**Lobby**:
Where two connected players agree on a fight: the host picks the game mode, and the guest accepts or declines it.
_Avoid_: Room, session, match

**Host**:
The player who opened the lobby and whose phone runs the fight.
_Avoid_: Server

**Guest**:
The player who joined the lobby with a join code.
_Avoid_: Client, peer

**Practice opponent**:
A wizard with a deck authored by the developer, which plays its spells on a timer.
_Avoid_: AI, bot, enemy
