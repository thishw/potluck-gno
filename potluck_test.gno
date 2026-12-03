package potluck

import (
	"strconv"
	"testing"
)

// Pure helpers can be unit-tested; anything that crosses a realm needs a
// filetest, because AssertOriginCall only passes for a message that entered the
// package (see filetests/scenario_filetest.gno).

func TestGnotFormatting(cur realm, t *testing.T) {
	cases := []struct {
		amount int64
		want   string
	}{
		{0, "0 GNOT"},
		{1_000_000, "1 GNOT"},
		{2_500_000, "2.5 GNOT"},
		{1_000, "0.001 GNOT"},
		{12_340_000, "12.34 GNOT"},
	}
	for _, c := range cases {
		if got := gnot(c.amount); got != c.want {
			t.Fatalf("gnot(%d) = %q, want %q", c.amount, got, c.want)
		}
	}
}

func TestShortAddr(cur realm, t *testing.T) {
	long := address("g1ekr6wszk3y7e8hwm0020q5jgtczcttlq94ntux")
	got := shortAddr(long)
	if got != "g1ekr6w…ntux" {
		t.Fatalf("shortAddr = %q", got)
	}
}

func TestRenderEmptyHome(cur realm, t *testing.T) {
	out := Render("")
	if !contains(out, "Potluck") {
		t.Fatalf("home page has no title")
	}
	if !contains(out, "No pots yet") {
		t.Fatalf("home page does not explain the empty state")
	}
}

func TestUnknownPath(cur realm, t *testing.T) {
	if out := Render("pot/999"); !contains(out, "Pot not found") {
		t.Fatalf("unknown pot should 404, got %q", out)
	}
	if out := Render("nope"); !contains(out, "Not found") {
		t.Fatalf("unknown path should 404, got %q", out)
	}
}

func TestRoundKey(cur realm, t *testing.T) {
	if roundKey(3) != "r3" {
		t.Fatalf("roundKey(3) = %q", roundKey(3))
	}
	if strconv.Itoa(3) != "3" {
		t.Fatalf("strconv guard")
	}
}

func contains(haystack, needle string) bool {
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
