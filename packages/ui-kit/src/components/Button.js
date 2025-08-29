"use strict";
Object.defineProperty(exports, "__esModule", { value: true });
exports.AppButton = void 0;
var jsx_runtime_1 = require("react/jsx-runtime");
var material_1 = require("@mui/material");
var AppButton = function (_a) {
    var label = _a.label, onClick = _a.onClick;
    return ((0, jsx_runtime_1.jsx)(material_1.Button, { variant: "contained", onClick: onClick, children: label }));
};
exports.AppButton = AppButton;
