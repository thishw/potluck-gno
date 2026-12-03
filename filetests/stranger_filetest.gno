// PKGPATH: gno.land/r/potlucktest
// A stranger cannot take a seat in someone else's pot.
package potlucktest

import (
	"chain"
	"testing"

	"gno.land/r/g1ekr6wszk3y7e8hwm0020q5jgtczcttlq94ntux/potluck"
)

func main(cur realm) {
	alice := chain.PackageAddress("test/alice")
	bob := chain.PackageAddress("test/bob")
	dave := chain.PackageAddress("test/dave")

	testing.SetOriginCaller(alice)
	testing.SetOriginSend(chain.Coins{})
	potluck.Create(cross(cur), "Private circle", 1_000_000, []address{alice, bob})

	testing.SetOriginCaller(dave)
	potluck.Join(cross(cur), 1)
}

// Error:
// only invited addresses can join this pot
