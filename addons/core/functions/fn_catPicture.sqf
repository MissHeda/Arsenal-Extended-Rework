/*
 * axr_fnc_catPicture - a picture path the catalogue can show: "" when the file is not there, because the engine would pop up a
 * message. Looked up once per path and game.
 * Arguments: 0: path as in the config <STRING>
 * Return: path <STRING>
 */
params [["_path", "", [""]]];
if (_path == "" || {(_path select [0, 1]) == "#"}) exitWith {_path};   // "#(argb,...": made by the engine, no file
private _known = uiNamespace getVariable "axr_catPics";
if (isNil "_known") then {
    _known = createHashMap;
    uiNamespace setVariable ["axr_catPics", _known];
};
_known getOrDefaultCall [_path, {
    private _other = if ((_path select [0, 1]) == "\") then {_path select [1]} else {"\" + _path};
    private _hits = [_path, _path + ".paa", _other, _other + ".paa"] select {fileExists _x};
    _hits param [0, ""]
}, true]
