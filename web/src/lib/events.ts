import { EventEmitter } from "node:events";

export type RealtimeEvent = {
  type: "sos" | "quote";
  action: "created" | "updated";
  at: string;
};

const globalForEvents = globalThis as unknown as {
  __motokmEvents?: EventEmitter;
};

function getEmitter(): EventEmitter {
  if (!globalForEvents.__motokmEvents) {
    const emitter = new EventEmitter();
    emitter.setMaxListeners(100);
    globalForEvents.__motokmEvents = emitter;
  }
  return globalForEvents.__motokmEvents;
}

export function emitRealtimeEvent(
  type: RealtimeEvent["type"],
  action: RealtimeEvent["action"],
) {
  const payload: RealtimeEvent = {
    type,
    action,
    at: new Date().toISOString(),
  };
  getEmitter().emit("change", payload);
}

export function subscribeRealtimeEvents(
  listener: (event: RealtimeEvent) => void,
): () => void {
  const emitter = getEmitter();
  emitter.on("change", listener);
  return () => {
    emitter.off("change", listener);
  };
}
