/*
 * axr_veh_fnc_photo - a picture of a vehicle for the tiles of the catalogue: the photo of the editor, else the drawing of the lists.
 * Arguments: 0: class <STRING>
 * Return: path <STRING>
 */
params ["_class"];
private _info = [_class] call axr_veh_fnc_info;
private _photo = [_info get "preview"] call axr_fnc_catPicture;
[_photo, _info get "picture"] select (_photo == "")
