#!/usr/bin/env bash
# Takes each part of the #54 follow-up out on its own; a test has to fail every time.
rc=0; T='TestMempool'; N='TestMempoolIntervalFilters|TestMempoolFetchFloorRequiresMatch|TestMempoolScriptFilterRequest'
m(){ rm -rf /w; cp -r /src /w; cd /w; perl -0pi -e "$3" "$2"; if cmp -s "$2" "/src/$2"; then echo "BROKEN $1 (nothing changed)"; rc=1; return; fi
go vet . >/tmp/v 2>&1 || { echo "BROKEN $1: $(tail -1 /tmp/v)"; rc=1; return; }
if go test -count=1 -run "$T" -skip "$N" . >/tmp/o 2>&1; then echo "SURVIVED $1"; rc=1; else echo "KILLED $1: $(grep -- '^--- FAIL' /tmp/o | awk '{print $3}' | tr '\n' ' ')"; fi; }
m "any key of ours counts" mempool_intervals.go 's/m\.holds\(tx, matched\)/m.holds(tx, func() map[string]struct{} { a := map[string]struct{}{}; for _, e := range m.entries() { a[string(e)] = struct{}{} }; return a }())/'
m "a broadcast always counts" neutrino.go 's/tx := mpTx\.Tx\n\tif tx == nil \{/tx := mpTx.Tx\n\tif _, ok := s.broadcastTxs.Load(mpTx.TxID); ok {\n\t\treturn true\n\t}\n\tif tx == nil {/'
m "the ID of a broadcast never counts" neutrino.go 's/sent, ok := s\.broadcastTxs\.Load\(mpTx\.TxID\)\n\t\tif !ok \{/sent, ok := s.broadcastTxs.Load(mpTx.TxID)\n\t\tif true || !ok {/'
m "spent scripts not looked at" neutrino.go 's/for _, script := range inputScripts\(txIn\) \{\n\t\t\tif holds/for _, script := range inputScripts(txIn)[:0] {\n\t\t\tif holds/'
m "categories not looked at" neutrino.go 's/!txOut\.TokenData\.IsEmpty\(\) &&/false \&\&/'
m "second half of the keys not looked at" mempool_intervals.go 's/addMatches\(matched, filter, key, entries\[half:\]\)//'
m "first half of the keys not looked at" mempool_intervals.go 's/addMatches\(matched, filter, key, entries\[:half\]\)//'
m "given addresses not in whole mempool requests" neutrino.go 's/s\.mempoolRequests\.watch\(s\.mempoolEntries\(addrs\)\)/_ = addrs/'
m "giving an address asks for the mempool" neutrino.go 's/s\.mempoolRequests\.watch\(s\.mempoolEntries\(addrs\)\)/s.mempoolRequests.request(s.mempoolEntries(addrs))/'
m "blocks only mode watches too" neutrino.go 's/if !s\.blocksOnly \{\n\t\ts\.mempoolRequests\.watch/if true {\n\t\ts.mempoolRequests.watch/'
m "scripts instead of keys on script filters" neutrino.go 's/if s\.filterType == wire\.GCSFilterScripts \{\n\t\t\tkey := /if false {\n\t\t\tkey := /'
exit $rc
