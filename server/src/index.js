// Steel Duel relay: one Durable Object per room code.
// The host sends game state, guests send input; the room only forwards messages.
export class Room {
  constructor(state) { this.state = state; }
  async fetch(req) {
    if (req.headers.get('Upgrade') !== 'websocket') return new Response('expected websocket', { status: 426 });
    const role = new URL(req.url).searchParams.get('role') === 'host' ? 'host' : 'guest';
    if (role === 'host' && this.state.getWebSockets('host').length) return new Response('room taken', { status: 409 });
    const [client, server] = Object.values(new WebSocketPair());
    this.state.acceptWebSocket(server, [role]);
    return new Response(null, { status: 101, webSocket: client });
  }
  webSocketMessage(ws, msg) {
    if (typeof msg !== 'string' || msg.length > 16384) return;
    if (msg === 'ping') { try { ws.send('pong'); } catch (e) {} return; }
    const fromHost = this.state.getTags(ws).includes('host');
    for (const t of this.state.getWebSockets(fromHost ? 'guest' : 'host')) { try { t.send(msg); } catch (e) {} }
  }
  webSocketClose(ws) {
    if (this.state.getTags(ws).includes('host'))
      for (const t of this.state.getWebSockets('guest')) { try { t.send('{"bye":1}'); } catch (e) {} }
    try { ws.close(); } catch (e) {}
  }
  webSocketError(ws) { this.webSocketClose(ws); }
}
export default {
  async fetch(req, env) {
    const m = new URL(req.url).pathname.match(/^\/room\/([A-Z0-9]{4})$/);
    if (!m) return new Response('steel duel relay ok', { headers: { 'access-control-allow-origin': '*' } });
    return env.ROOMS.get(env.ROOMS.idFromName(m[1])).fetch(req);
  },
};
