local Config = {
    Version = "0.4.0",
    GridSize = 22,
    MaxSpeed = 355,
    StudsPerMeter = 3.57142857,
    TrackWidth = 42,
    CarLength = 19.5,
    CarWidth = 7.2,
    UseNativeVisual = false, -- leave off for the animated, team-textured GLB conversion
    CarModelYaw = 0, -- FWS26.glb faces local -Z
    InputHz = 20,
    SnapshotHz = 8,
    StepHz = 30,
    DefaultLaps = 10,
    Teams = {
        {name="Apex Racing", short="APX", color=Color3.fromRGB(230,60,63)},
        {name="Argent Motorsport", short="ARG", color=Color3.fromRGB(170,186,199)},
        {name="Orion Racing", short="ORI", color=Color3.fromRGB(74,115,239)},
        {name="Citrus Motorsport", short="CIT", color=Color3.fromRGB(255,133,39)},
        {name="Emerald GP", short="EMR", color=Color3.fromRGB(43,191,132)},
        {name="Velocity Racing", short="VEL", color=Color3.fromRGB(44,190,225)},
        {name="Titan Motorsport", short="TTN", color=Color3.fromRGB(223,231,240)},
        {name="Phantom GP", short="PHM", color=Color3.fromRGB(153,87,235)},
        {name="Nova Racing", short="NVA", color=Color3.fromRGB(238,95,185)},
        {name="Vertex Motorsport", short="VTX", color=Color3.fromRGB(226,197,50)},
        {name="Atlas GP", short="ATL", color=Color3.fromRGB(178,74,82)},
    },
}
return Config
