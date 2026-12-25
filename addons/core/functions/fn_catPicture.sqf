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
    // the engine adds ".paa" itself to a path without an ending. One look at a time: a file that is not there is slow to search
    private _tries = [_path, _other];
    if !("." in ((_path splitString "\/") param [-1, ""])) then {_tries = [_path + ".paa", _other + ".paa"]};
    private _i = _tries findIf {fileExists _x};
    _tries param [_i, ""]
}, true]
