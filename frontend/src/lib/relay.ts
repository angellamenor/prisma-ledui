// Conexión con el relé (WebSocket). Reconecta sola si se corta.
import { WS_URL } from './config';

type Msg = Record<string, unknown> & { type: string };

class Link {
  private ws: WebSocket | null = null;
  private closed = false;
  private retry = 0;
  online = false;
  constructor(private url: string, private onMsg: (m: Msg) => void,
              private onOpen: () => void, private onStatus: (online: boolean) => void) {}

  connect() {
    this.closed = false;
    const ws = new WebSocket(this.url);
    this.ws = ws;
    ws.onopen = () => { this.retry = 0; this.online = true; this.onStatus(true); this.onOpen(); };
    ws.onmessage = (e) => { try { this.onMsg(JSON.parse(e.data)); } catch { /* ignorar */ } };
    ws.onclose = () => {
      this.online = false; this.onStatus(false);
      if (this.closed) return;
      const wait = Math.min(15000, 1000 * 2 ** this.retry++);
      setTimeout(() => !this.closed && this.connect(), wait);
    };
    ws.onerror = () => ws.close();
  }
  send(m: Msg) { if (this.ws?.readyState === WebSocket.OPEN) { this.ws.send(JSON.stringify(m)); return true; } return false; }
  close() { this.closed = true; this.ws?.close(); }
}

export function teacherLink(room: string, hello: Msg, onMsg: (m: Msg) => void, onStatus: (o: boolean) => void) {
  const l: Link = new Link(`${WS_URL}/ws/${room}/teacher`, onMsg, () => l.send(hello), onStatus);
  l.connect();
  return l;
}

export function studentLink(room: string, onMsg: (m: Msg) => void, onOpen: () => void, onStatus: (o: boolean) => void) {
  const l = new Link(`${WS_URL}/ws/${room}/student`, onMsg, onOpen, onStatus);
  l.connect();
  return l;
}
