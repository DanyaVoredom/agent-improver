"use strict";

// Edit these constants before loading the script.
const TARGET_CLASS = "com.example.Target";
const TARGET_METHOD = "targetMethod";
const TARGET_OVERLOAD = null; // Example: ['java.lang.String', 'int'] or null for every overload.

function describe(value) {
  try {
    return String(value);
  } catch (error) {
    return "<unprintable>";
  }
}

function hookOverload(overload) {
  const signature = overload.argumentTypes
    .map((type) => type.className)
    .join(", ");
  overload.implementation = function () {
    const args = Array.prototype.slice.call(arguments);
    send({
      event: "enter",
      class: TARGET_CLASS,
      method: TARGET_METHOD,
      signature,
      args: args.map(describe),
    });
    try {
      const result = overload.call(this, ...args);
      send({
        event: "leave",
        method: TARGET_METHOD,
        signature,
        result: describe(result),
      });
      return result;
    } catch (error) {
      send({
        event: "throw",
        method: TARGET_METHOD,
        signature,
        error: describe(error),
      });
      throw error;
    }
  };
}

Java.perform(function () {
  const Target = Java.use(TARGET_CLASS);
  const overloads = Target[TARGET_METHOD].overloads;
  let hooked = 0;

  overloads.forEach(function (overload) {
    const names = overload.argumentTypes.map((type) => type.className);
    if (TARGET_OVERLOAD && names.join(",") !== TARGET_OVERLOAD.join(",")) {
      return;
    }
    hookOverload(overload);
    hooked += 1;
  });

  send({ event: "ready", class: TARGET_CLASS, method: TARGET_METHOD, hooked });
});
