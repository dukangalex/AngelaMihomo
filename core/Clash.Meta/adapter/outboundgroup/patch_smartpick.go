package outboundgroup

import C "github.com/metacubex/mihomo/constant"

// SmartPick, when set by the embedding app, may take over the
// member choice of URLTest groups that have no manual fixed
// selection. It receives the group name, the group's test URL,
// the current members and the member in use (nil before the
// first pick); returning nil keeps the kernel's own
// fastest-alive choice. The hook runs inside the pick
// single-flight, so it must be cheap and must not dial.
var SmartPick func(group, testURL string, members []C.Proxy, current C.Proxy) C.Proxy

// ResetPick drops the cached pick so the next dial re-runs the
// selection (used after the health ranking changes).
func (u *URLTest) ResetPick() {
	u.fastSingle.Reset()
}

func (u *URLTest) smartPick(members []C.Proxy) C.Proxy {
	if SmartPick == nil || u.selected != "" {
		return nil
	}
	return SmartPick(u.Name(), u.testUrl, members, u.fastNode)
}
