class CfgFunctions
{
    class KOLMI_MELB
    {recompile=1;
        tag = "KOLMI_MELB";
        class functions
        {recompile=1;
            class MFD_toggle
            {
                file = QPATHTOF(functions\fnc_MELB_toggleFLIR.sqf);
                description = "MELB MFD Toggle";
            };
            class Handler
            {
                file = QPATHTOF(functions\fnc_MELB_handler.sqf);
                description = "MELB Handler";
            };
            class FLIRHandler
            {
                file = QPATHTOF(functions\fnc_FLIRHandler.sqf);
                description = "MELB FLIR Handler";
            };
            class tailNumber
            {
                file = QPATHTOF(functions\fnc_MELB_tailNumber.sqf);
                description = "Tail number handler for MELB";
            };
        };
    };
};
