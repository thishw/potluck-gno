// PKGPATH: gno.land/r/potlucktest
// A stranger cannot take a seat in someone else's pot.
package potlucktest

import (
	"chain"
	"testing"

	"gno.land/r/g1edtfn9ycj7h2du6mzwxen7w322fc3zwy2an8pm/potluck"
)

func main(cur realm) {
	alice := chain.PackageAddress("test/alice")
	bob := chain.PackageAddress("test/bob")
	dave := chain.PackageAddress("test/dave")

	testing.SetOriginCaller(alice)
	testing.SetOriginSend(chain.Coins{})
	potluck.Create(cross(cur), "Private circle", 1_000_000, alice, bob)

	testing.SetOriginCaller(dave)
	potluck.Join(cross(cur), 1)
}

// Error:
// only invited addresses can join this pot
