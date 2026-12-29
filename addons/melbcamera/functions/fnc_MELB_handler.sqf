#include "../script_component.hpp"
/*
UH1Y Flir camera handling script
handles monitor stuff

a: reyhard
*/
disableSerialization;

params ["_display"];

uiNamespace setVariable ["MELB_Ctrl", _display];

TRACE_1("MELB handler initialized",_display);

/*
heli
camera mode + zoom refresh loop [0.1 sec]
*/
[_display] spawn
{
    disableSerialization;
    params ["_display"];
    sleep 0.1;

    private _w    = _display displayCtrl 120;
    if(isNull _w)exitWith{};

    private _p    = missionNamespace getVariable ["bis_fnc_moduleRemoteControl_unit", player];
    private _v    = vehicle _p;

    /*
        core r2t handling
        the display can be recreated while the previous loop is still asleep,
        so a camera it left behind is removed before a new one takes over rendertarget0
    */
    if(!isNil "melb_cam")then
    {
        melb_cam cameraEffect ["terminate", "back", "rendertarget0"];
        camDestroy melb_cam;
    };

    melbFlir = _v;

    private _cam = "camera" camCreate [0,0,0];
    melb_cam = _cam;
    _cam cameraEffect ["Internal", "Back", "rendertarget0"];
    _cam attachTo [_v, [0,0,0], "commanderview"];

    private _ehID = addMissionEventHandler ["Draw3D", {
        if(isNil "melb_cam" || {isNil "melbFlir"})exitWith{};
        private _dir = if(alive gunner melbFlir)then
        {
            (melbFlir selectionPosition "laserstart")
                vectorFromTo
            (melbFlir selectionPosition "commanderview")
        }else{
            // nobody operates the turret - follow the pilot camera instead
            getPilotCameraDirection melbFlir
        };
        private _up = _dir vectorCrossProduct [-(_dir select 1), _dir select 0, 0];
        // looking straight down there is no horizontal reference, use the nose of the helicopter
        if(vectorMagnitude _up < 0.001)then{_up = [0,1,0];};
        melb_cam setVectorDirAndUp [_dir, _up];
    }];

    private _oldMode = -1;
    private _oldZoom = -1;

    while{!isNull _w && {!isNull _cam}}do
    {
        private _mode = _v getVariable ["MELB_mode",0];
        if(_mode != _oldMode)then
        {
            _cam cameraEffect ["terminate", "back", "rendertarget0"];
            _cam cameraEffect ["Internal", "Back", "rendertarget0"];
            switch(_mode)do
            {
                case 0: { "rendertarget0" setPiPEffect [3,1,1,0.8,-0.01,[0,0,0,0],[1,1,1,1],[1,1,1,0]]; };
                case 1: { "rendertarget0" setPiPEffect [3,1,1,3.5,0,[0,0,0,0],[0.5,1,0.5,0],[1,1,1,0]]; };
                case 2: { "rendertarget0" setPiPEffect [2]; };
            };
            _oldMode = _mode;
        };

        private _zoom = _v getVariable ["MELB_zoom",42];
        if(_zoom > 0 && {_zoom != _oldZoom})then
        {
            _cam camSetFov (12/_zoom);
            _cam camCommit 0;
            _oldZoom = _zoom;
        };

        sleep 0.1;
    };

    removeMissionEventHandler ["Draw3D",_ehID];

    // a newer display may already own the camera - do not touch it then
    if(!isNil "melb_cam" && {melb_cam isEqualTo _cam})then
    {
        _cam cameraEffect ["terminate", "back", "rendertarget0"];
        camDestroy _cam;
        melb_cam = nil;
        melbFlir = nil;
    };
};
