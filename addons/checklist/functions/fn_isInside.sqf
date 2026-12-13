// Is a screen position inside a shown control? Params: 0: control, 1: [x, y]
params ["_ctrl", "_pos"];
_pos params [["_px", -1], ["_py", -1]];
(ctrlPosition _ctrl) params ["_cx", "_cy", "_cw", "_ch"];
ctrlShown _ctrl && {_px >= _cx} && {_px <= _cx + _cw} && {_py >= _cy} && {_py <= _cy + _ch}
