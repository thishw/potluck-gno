// PKGPATH: gno.land/r/potlucktest
// A payment that is not exactly one round's contribution is refused, so no
// coins can be stranded in the realm.
package potlucktest

import (
	"chain"
	"testing"

	"gno.land/r/g1edtfn9ycj7h2du6mzwxen7w322fc3zwy2an8pm/potluck"
)

func main(cur realm) {
	alice := chain.PackageAddress("test/alice")
	bob := chain.PackageAddress("test/bob")

	testing.SetOriginCaller(alice)
	testing.SetOriginSend(chain.Coins{})
	potluck.Create(cross(cur), "Strict circle", 2_000_000, alice, bob)

	testing.SetOriginCaller(bob)
	potluck.Join(cross(cur), 1)

	testing.SetOriginSend(chain.Coins{{"ugnot", 1_000_000}})
	potluck.Pay(cross(cur), 1)
}

// Error:
// attach exactly the round contribution: 2000000 ugnot
