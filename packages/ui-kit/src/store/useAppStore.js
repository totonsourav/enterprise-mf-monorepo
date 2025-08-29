"use strict";
Object.defineProperty(exports, "__esModule", { value: true });
exports.useAppStore = void 0;
var zustand_1 = require("zustand");
exports.useAppStore = (0, zustand_1.create)(function (set) { return ({
    user: null,
    counter: 0,
    setUser: function (u) { return set({ user: u }); },
    increment: function () { return set(function (s) { return ({ counter: s.counter + 1 }); }); }
}); });
