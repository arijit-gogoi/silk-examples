// usage: node wsclient.mjs <name> <msg>...   connects, sends each message, prints replies, closes
const [name, ...msgs] = process.argv.slice(2);
const ws = new WebSocket("ws://127.0.0.1:9001/");
let got = 0;
ws.onopen = () => { console.log(`[${name}] open`); for (const m of msgs) ws.send(m); };
ws.onmessage = (e) => { console.log(`[${name}] <- ${e.data}`); if (++got === msgs.length) ws.close(1000, "bye"); };
ws.onclose = (e) => console.log(`[${name}] closed code=${e.code}`);
ws.onerror = (e) => console.log(`[${name}] error ${e.message ?? ""}`);
