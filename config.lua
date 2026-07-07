Config = {
    -- Where brand-new characters (no saved position) spawn: Legion Square.
    defaultSpawn = { x = 195.17, y = -933.77, z = 30.69, heading = 144.5 },

    -- Starting balances for new characters.
    startingCash = 500,
    startingBank = 5000,

    -- How often every online player is written back to the database (ms).
    autosaveInterval = 5 * 60 * 1000,

    -- How often clients report their position to the server (ms).
    positionReportInterval = 60 * 1000,
}
