"use strict";

// Edit these constants before loading the script.
const MODULE_NAME = "libfoo.so";
const EXPORT_NAME = ""; // Set to a symbol name, or leave empty to use OFFSET.
const OFFSET = 0x1234; // Used only when EXPORT_NAME is empty.

function hex(value) {
  return value.toString();
}

function hook(address, label) {
  Interceptor.attach(address, {
    onEnter: function (args) {
      this.args = [hex(args[0]), hex(args[1]), hex(args[2]), hex(args[3])];
      send({ event: "enter", label, args: this.args });
    },
    onLeave: function (retval) {
      send({ event: "leave", label, ret: hex(retval) });
    },
  });
}

const module = Process.getModuleByName(MODULE_NAME);
const address = EXPORT_NAME
  ? Module.getExportByName(MODULE_NAME, EXPORT_NAME)
  : module.base.add(OFFSET);

send({
  event: "ready",
  module: MODULE_NAME,
  base: module.base.toString(),
  address: address.toString(),
  label: EXPORT_NAME || `offset:${OFFSET}`,
});

hook(address, EXPORT_NAME || `${MODULE_NAME}+${OFFSET}`);
