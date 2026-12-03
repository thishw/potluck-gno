// PKGPATH: gno.land/r/potlucktest
// A full circle of a small pot: create, join, pay, pay out, miss, drop.
package potlucktest

import (
	"chain"
	"chain/banker"
	"testing"

	"gno.land/r/g1ekr6wszk3y7e8hwm0020q5jgtczcttlq94ntux/potluck"
)

var (
	alice = chain.PackageAddress("test/alice")
	bob   = chain.PackageAddress("test/bob")
	carol = chain.PackageAddress("test/carol")
	dave  = chain.PackageAddress("test/dave")
)

const potPath = "gno.land/r/g1ekr6wszk3y7e8hwm0020q5jgtczcttlq94ntux/potluck"

func check(cond bool, msg string) {
	if !cond {
		panic("FAILED: " + msg)
	}
}

func fund(addr address, amount int64) {
	testing.IssueCoins(addr, chain.Coins{{"ugnot", amount}})
}

func bal(addr address) int64 {
	return banker.NewReadonlyBanker().GetCoin(addr, "ugnot")
}

func has(haystack, needle string) bool {
	if len(needle) == 0 {
		return true
	}
	for i := 0; i+len(needle) <= len(haystack); i++ {
		if haystack[i:i+len(needle)] == needle {
			return true
		}
	}
	return false
}

func main(cur realm) {
	fund(alice, 100_000_000)
	fund(bob, 100_000_000)
	fund(carol, 100_000_000)
	fund(dave, 100_000_000)

	// 1. alice opens a 2 GNOT circle with bob and carol
	testing.SetOriginCaller(alice)
	testing.SetOriginSend(chain.Coins{})
	id := potluck.Create(cross(cur), "Friday circle", 2_000_000, []address{alice, bob, carol})
	check(id == 1, "first pot is id 1")
	page := potluck.Render("pot/1")
	check(has(page, "Friday circle"), "pot page names the pot")
	check(has(page, "not started"), "pot waits for joiners")
	check(has(page, "2 GNOT"), "contribution is shown in GNOT")

	// 2. invited members join; the pot starts when the last seat is filled
	testing.SetOriginCaller(bob)
	potluck.Join(cross(cur), id)
	check(has(potluck.Render("pot/1"), "Waiting for"), "pot still open after one join")
	testing.SetOriginCaller(carol)
	potluck.Join(cross(cur), id)
	check(has(potluck.Render("pot/1"), "1/3"), "round counter starts at 1 of 3")

	// 3. everyone pays round 1; the last payment pays out the round
	testing.SetOriginCaller(alice)
	testing.SetOriginSend(chain.Coins{{"ugnot", 2_000_000}})
	banker.NewBanker(banker.BankerTypeRealmSend, cur).SendCoins(alice, chain.PackageAddress(potPath), chain.Coins{{"ugnot", 2_000_000}})
	potluck.Pay(cross(cur), id)

	testing.SetOriginCaller(bob)
	testing.SetOriginSend(chain.Coins{{"ugnot", 2_000_000}})
	banker.NewBanker(banker.BankerTypeRealmSend, cur).SendCoins(bob, chain.PackageAddress(potPath), chain.Coins{{"ugnot", 2_000_000}})
	potluck.Pay(cross(cur), id)
	check(has(potluck.Render("pot/1"), "1/3"), "round does not advance early")

	testing.SetOriginCaller(carol)
	testing.SetOriginSend(chain.Coins{{"ugnot", 2_000_000}})
	banker.NewBanker(banker.BankerTypeRealmSend, cur).SendCoins(carol, chain.PackageAddress(potPath), chain.Coins{{"ugnot", 2_000_000}})
	potluck.Pay(cross(cur), id)
	check(has(potluck.Render("pot/1"), "2/3"), "round advances after the last payment")
	check(has(potluck.Render(""), "1/3"), "home shows one member received")
	check(bal(chain.PackageAddress(potPath)) == 0, "the round's coins all left the realm")

	// 4. round 2: alice misses, the creator closes the round
	testing.SetOriginCaller(bob)
	testing.SetOriginSend(chain.Coins{{"ugnot", 2_000_000}})
	banker.NewBanker(banker.BankerTypeRealmSend, cur).SendCoins(bob, chain.PackageAddress(potPath), chain.Coins{{"ugnot", 2_000_000}})
	potluck.Pay(cross(cur), id)
	testing.SetOriginCaller(carol)
	testing.SetOriginSend(chain.Coins{{"ugnot", 2_000_000}})
	banker.NewBanker(banker.BankerTypeRealmSend, cur).SendCoins(carol, chain.PackageAddress(potPath), chain.Coins{{"ugnot", 2_000_000}})
	potluck.Pay(cross(cur), id)

	testing.SetOriginCaller(alice)
	testing.SetOriginSend(chain.Coins{})
	potluck.CloseRound(cross(cur), id)
	page = potluck.Render("pot/1")
	check(has(page, "3/3"), "round advances after close")
	check(has(page, "missed round 2"), "a miss is recorded")

	// 5. round 3: alice misses again and is dropped from the circle
	testing.SetOriginCaller(bob)
	testing.SetOriginSend(chain.Coins{{"ugnot", 2_000_000}})
	banker.NewBanker(banker.BankerTypeRealmSend, cur).SendCoins(bob, chain.PackageAddress(potPath), chain.Coins{{"ugnot", 2_000_000}})
	potluck.Pay(cross(cur), id)
	testing.SetOriginCaller(carol)
	testing.SetOriginSend(chain.Coins{{"ugnot", 2_000_000}})
	banker.NewBanker(banker.BankerTypeRealmSend, cur).SendCoins(carol, chain.PackageAddress(potPath), chain.Coins{{"ugnot", 2_000_000}})
	potluck.Pay(cross(cur), id)
	testing.SetOriginCaller(alice)
	testing.SetOriginSend(chain.Coins{})
	potluck.CloseRound(cross(cur), id)
	page = potluck.Render("pot/1")
	check(has(page, "dropped from the circle"), "second miss drops the seat")

	// 6. money only ever moved between members
	check(bal(chain.PackageAddress(potPath)) == 0, "the realm holds nothing after the circle ends")
	check(bal(dave) == 100_000_000, "a non-member never paid anything")

	println("scenario ok")
}

// Output:
// scenario ok
