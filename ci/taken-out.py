# Writes one copy of the snapshot for each fix taken out, and prints the names.
import os,shutil,sys
src,out=sys.argv[1:3]
M={
 'fee':('neutrino.go',"	off := s.txRelayOff.Load()\n	if off {","	off := false\n	if off {",'TestMempoolRequestFeeFilter'),
 'lock':('mempool.go',"	callbacks := mp.add(tx)\n","	callbacks := mp.add(tx)\n	mp.mtx.Lock()\n	defer mp.mtx.Unlock()\n",'TestMempoolCallbackUnlocked'),
 'ownwait':('mempool_intervals.go',"iv.tries > 0 || req != nil && !now.Before(req.sent.Add(req.wait))","iv.tries > 0 || req != nil && now.IsZero()",'TestMempoolIntervalUnanswered'),
 'heard':('mempool_intervals.go',"	m.lastTxs = m.now()\n","	m.lastTxs = m.now()\n	m.heard = m.lastTxs\n",'TestMempoolFeedQuiet'),
 'forget':('mempool_request.go',"					r.forget()\n","",'TestMempoolRequestNewEntry'),
 'fresh':('mempool_request.go',"			delete(r.fresh, string(entry))\n","			_ = entry\n",'TestMempoolRequestNewEntry'),
 'score':('neutrino.go',"		scoreUnanswered(old, unanswered)\n","		_ = unanswered\n",'TestMempoolFeedReplacedOverTheWire'),
 'store':('neutrino.go',"	s.broadcastTxs.Store(tx.TxHash(), struct{}{})\n","",'TestMempoolOurs'),
 'answering':('mempool_intervals.go'," &&\n			(len(m.requests) == 0 || m.timeUp(now))","",'TestMempoolFeedQuietAnswering'),
 'answer':('mempool_intervals.go',"		if now.Before(asked.Add(mpMempoolAnswerWait)) {","		if now.Before(asked) {",'TestMempoolAnswerNotAnnounced'),
 'order':('neutrino.go',"	old := s.mempoolFeed.Load()\n	var unanswered uint32\n","	old := s.mempoolFeed.Load()\n	m.checkQuiet()\n	var unanswered uint32\n",'TestMempoolFeedOverTheWire'),
}
for n,(f,a,b,t) in M.items():
    d=os.path.join(out,n); shutil.copytree(src,d); p=os.path.join(d,f); s=open(p).read()
    assert s.count(a)==1,(n,s.count(a)); open(p,'w').write(s.replace(a,b)); print(n,t)
