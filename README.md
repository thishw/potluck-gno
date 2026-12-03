# Potluck — a rotating savings circle for Gno.land

**Live on the Onyx testnet:** https://onyx.testnets.gno.land/r/g1edtfn9ycj7h2du6mzwxen7w322fc3zwy2an8pm/potluck
**Demo video:** https://youtu.be/yLXVjAaeTdg

Potluck puts a *gye* (계, a Korean rotating savings circle — also called ROSCA, *susu*, *tanda*, *chit fund*) on chain. A small group of people who already trust each other fix a contribution and take turns collecting the whole round. Today that usually means one member holds everyone's money in a bank account and keeps the ledger in a notebook. Potluck removes the treasurer while keeping the circle.

The realm holds the coins between rounds and **cannot move them anywhere except to the member whose turn it is**. There is no admin key, no withdraw function, and no fee.

```
 round 1   alice pays 2 GNOT ─┐
           bob   pays 2 GNOT ─┼─▶ realm holds 6 GNOT ─▶ alice   (turn 1)
           carol pays 2 GNOT ─┘

 round 2   alice pays 2 GNOT ─┐
           bob   pays 2 GNOT ─┼─▶ realm holds 6 GNOT ─▶ bob     (turn 2)
           carol pays 2 GNOT ─┘
 ...
 everyone has received the pot exactly once — the circle is finished
```

## Why a realm helps

A circle is a financial product that only exists because everyone is in it together. The two things that go wrong in practice are the treasurer (accidental loss, or worse) and the record (who paid which round, who is behind). Potluck makes both public and mechanical:

- the pot lives at the realm address, not at a person's;
- the payout happens **in the same transaction as the last payment of the round** — there is no "withdraw" step a treasurer could skip;
- the round table, who paid, who missed and who already received are readable by anyone, from `Render`, forever;
- the payout order is fixed when the pot starts and cannot be changed afterwards.

## How it works

| Step | Call | Who | What happens |
| --- | --- | --- | --- |
| 1 | `Create(name, amount, members)` | the organiser | seats 2–12 addresses, contribution fixed in `ugnot`; the caller is seated |
| 2 | `Join(id)` | each invited address | accepts the seat; **the last seat to join starts the pot** |
| 3 | `Pay(id)` with coins attached | each member | records one round's contribution; when the round is covered the realm pays the receiver and the round advances |
| 4 | `CloseRound(id)` | the organiser only | ends a round that will not be fully paid; the receiver still gets what was collected, non-payers take a miss |

Two misses drop a seat (`Out`): it stops paying and stops receiving. A dropped member who already received keeps the pot they received — that is the social penalty the circle agreed to, and it is visible on chain.

`Render` serves three pages: the pot list (`/`), a pot dashboard (`pot/{id}`) and the rules (`help`).

## Commands

```sh
# create a 2 GNOT circle with two friends (the caller must be in the list)
gnokey maketx call -pkgpath gno.land/r/<addr>/potluck -func Create \
  -args "Friday circle" -args "2000000" -args "g1you..." -args "g1friend..." \
  -gas-fee 1000000ugnot -gas-wanted 20000000 <key>

# accept the seat (the pot starts on the last join)
gnokey maketx call -pkgpath gno.land/r/<addr>/potluck -func Join -args 1 <key>

# pay this round — the coins are the contribution
gnokey maketx call -pkgpath gno.land/r/<addr>/potluck -func Pay -args 1 \
  -send 2000000ugnot -gas-fee 1000000ugnot -gas-wanted 20000000 <key>

# read the pot without a wallet
gnokey query vm/qrender -data "gno.land/r/<addr>/potluck:pot/1" \
  -remote https://rpc.onyx.testnets.gno.land:443
```

## What the code guarantees

| Property | Where |
| --- | --- |
| Only a direct wallet call can create, join, close or pay (`AssertOriginCall` + `cur.Previous()`), so no realm can act on someone's behalf | `Create`, `Join`, `Pay`, `CloseRound` |
| A payment must be **exactly** one round's contribution — overpayment cannot be stranded, underpayment cannot buy a round | `Pay` |
| Coins leave the realm only to `nextReceiver(p)`, always from the realm's own address, and only for `amount × payments` of the current round | `settle` |
| The rotation is fixed at start (`Order`), so nobody can reorder who gets paid next | `maybeStart` |
| `Render` only reads: no state is written while a page is drawn | `Render` |
| A round cannot close before anybody paid, and only the organiser can close it | `CloseRound` |

Coins on Gno are push-only: a realm cannot pull from a wallet, so `Pay` reads the message envelope with `unsafe.OriginSend()`. That is why a payment is a `maketx call -send`, and why the realm has nothing to approve.

## Tests

```sh
gno test ./...          # unit tests (pure helpers, Render)
gno test ./... -v       # + filetests
```

The filetests run a whole circle against the real realm entry points:

- `scenario_filetest.gno` — three members, three rounds, one member missing twice and being dropped; asserts round advance, payout, the realm balance ending at zero, and that a non-member never paid.
- `stranger_filetest.gno` — a non-member cannot take a seat.
- `notcreator_filetest.gno` — a member who is not the organiser cannot close a round.
- `underpay_filetest.gno` — a wrong amount is refused.

## Layout

```
potluck.gno            the realm (≈600 lines)
potluck_test.gno       unit tests for the pure helpers and Render
filetests/             golden tests that run full circles
gnomod.toml            module gno.land/r/<addr>/potluck
```

## Limits and next steps

- Rounds advance by payment or by the organiser, not by a clock. Gno has `ChainHeight()` but no reliable wall clock inside a realm, so a deadline would need a block-height window and a keeper; the current design keeps the state machine honest instead of approximating time.
- Contributions are native `ugnot`. A GRC20 version would let a circle run in a stablecoin, which is what a real gye would want.
- Reputation across circles (a member's miss history is per pot) would be the natural next realm — and a good fit for the composability the platform is built around.
