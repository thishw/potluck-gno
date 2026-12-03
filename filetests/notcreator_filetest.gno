// PKGPATH: gno.land/r/potlucktest
// A member who is not the creator cannot close a round.
package potlucktest

import (
	"chain"
	"chain/banker"
	"testing"

	"gno.land/r/g1edtfn9ycj7h2du6mzwxen7w322fc3zwy2an8pm/potluck"
)

const potPath = "gno.land/r/g1edtfn9ycj7h2du6mzwxen7w322fc3zwy2an8pm/potluck"

func main(cur realm) {
	alice := chain.PackageAddress("test/alice")
	bob := chain.PackageAddress("test/bob")

	testing.IssueCoins(bob, chain.Coins{{"ugnot", 10_000_000}})

	testing.SetOriginCaller(alice)
	testing.SetOriginSend(chain.Coins{})
	potluck.Create(cross(cur), "Closed circle", 1_000_000, alice, bob)

	testing.SetOriginCaller(bob)
	potluck.Join(cross(cur), 1)

	testing.SetOriginSend(chain.Coins{{"ugnot", 1_000_000}})
	banker.NewBanker(banker.BankerTypeRealmSend, cur).SendCoins(bob, chain.PackageAddress(potPath), chain.Coins{{"ugnot", 1_000_000}})
	potluck.Pay(cross(cur), 1)

	potluck.CloseRound(cross(cur), 1)
}

// Error:
// only the creator can close a round
