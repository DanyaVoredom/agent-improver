"use strict";

const MAX_BYTES = 64;

function toHex(buffer) {
  if (!buffer) {
    return "";
  }
  const bytes = new Uint8Array(buffer);
  let out = "";
  for (let i = 0; i < bytes.length; i += 1) {
    out += bytes[i].toString(16).padStart(2, "0");
  }
  return out;
}

function readBuffer(pointer, length) {
  const size = Math.min(length.toInt32(), MAX_BYTES);
  if (size <= 0) {
    return "";
  }
  return toHex(pointer.readByteArray(size));
}

function hookSymbol(name, bufferIndex, lengthIndex, direction) {
  const address = Module.findExportByName(null, name);
  if (!address) {
    send({ event: "missing", symbol: name });
    return;
  }
  Interceptor.attach(address, {
    onEnter: function (args) {
      this.length = args[lengthIndex];
      send({
        event: direction,
        symbol: name,
        pointer: args[bufferIndex].toString(),
        length: this.length.toInt32(),
        data: readBuffer(args[bufferIndex], this.length),
      });
    },
  });
  send({ event: "hooked", symbol: name });
}

hookSymbol("SSL_write", 1, 2, "write");
hookSymbol("SSL_read", 1, 2, "read");
