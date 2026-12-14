SPOTS = {}
SPOTS["lagouvardos"] = dict(
    name="Lagouvardos",
    region="Peloponnese",          # Messinia, west coast
    country="Greece",

    # Location (beach itself; wave_point() snaps to the nearest sea cell)
    lat=37.091626,
    lon=21.581280,

    # Geometry, all "coming from" degrees
    # TODO: should i differentiate "spot facing" vs "beach facing"? so like for swell direction vs wind direction?
    facing=260,                    # beach looks WSW/W (map shows a N-S coast, sea to the west)
    window=60,                     # swell window 200-320, covers SSW through NW
    ideal_swell_dir=(235, 285),    # WSW to W is the sweet spot

    # Size and period (starting guesses, tune from real sessions)
    min_hs=1.0,                    # below this, "not surfable"
    max_hs=3.0,                    # above this, closes out / too much
    min_period=4.0,                # short-fetch Med chop floor
    ideal_period=(6.0, 10.0),

    min_power_kw_m=4.0,      # below this: too weak
    ideal_power_kw_m=15.0,    # full energy score at or above this

    # Wind, relative to facing 260 (offshore blows from the east)
    offshore_dir=(40, 130),        # clean
    max_onshore_kn=8,              # beyond this, wind waves dominate and it gets messy
    max_offshore_kn=20,            # beyond this, it blows the face out flat
    max_crossshore_kn=10,

    # Type
    break_type="beach",
    notes="Exposed beach break, works occasionally. Best on W/WSW swell with E wind.",
)

SPOTS["krokala"] = dict(
    name="Krokala",
    region="Peloponnese",          # Messinia, southwest coast near Foinikounda
    country="Greece",

    # Location
    lat=36.800252,
    lon=21.737640,

    # Geometry, all "coming from" degrees
    facing=265,                    # beach looks W (the cone points due west, swell arrow W 277)
    window=55,                     # swell window 210-320, open to SW through NW
    ideal_swell_dir=(240, 290),    # WSW to WNW

    # Size and period (starting guesses, tune from real sessions)
    min_hs=1.5,                    # small bay, but the model Hs is offshore so keep a floor
    max_hs=4.5,
    min_period=4.0,
    ideal_period=(6.0, 10.0),

    min_power_kw_m=5.0,      # below this: too weak
    ideal_power_kw_m=20.0,    # full energy score at or above this

    # Wind, relative to facing 265 (offshore blows from the east)
    offshore_dir=(45, 135),
    max_onshore_kn=15, 
    max_offshore_kn=25,
    max_crossshore_kn=20,

    # Type
    break_type="beach",
    notes="Open to the W. Works on W/WSW swell with E wind, like Lagouvardos but a bit more sheltered.",
)

SPOTS["vouliagmeni"] = dict(
    name="Vouliagmeni",
    region="Attica",               # Saronic Gulf, Athens Riviera
    country="Greece",

    # Location (approximate; wave_point() snaps to nearest sea cell)
    lat=37.812273,
    lon=23.777291,

    # Geometry, all "coming from" degrees
    facing=180,                    # bay mouth opens due south (map shows the cone pointing S)
    window=40,                     # swell window 140-220, narrow because the bay is sheltered
    ideal_swell_dir=(165, 205),    # S to SSW

    # Size and period (starting guesses, tune from real sessions)
    min_hs=1.0,                    # sheltered bay, so smaller waves count - like maybe the nearest cell says small bc it's tucked away somewhere, we want to under estimate
    max_hs=2.5,
    min_period=4.0,                # Saronic events are short-period wind waves
    ideal_period=(5.0, 10.0),

    min_power_kw_m=4.0,      # below this: too weak
    ideal_power_kw_m=10.0,    # full energy score at or above this

    # Wind, relative to facing 180 (offshore blows from the north)
    offshore_dir=(320, 40),        # wraps through 0, so use angdiff(), not a plain range check
    max_onshore_kn=15,             # south wind makes the waves here, but too much turns it to mush
    max_offshore_kn=20,
    max_crossshore_kn=15,

    break_type="beach/bay",
    notes="Saronic Gulf: only works on S/SSW wind events (notos). Short period, wind dependent.",
)

SPOTS["messakti"] = dict(
    name="Messakti",
    region="Ikaria",
    country="Greece",

    # Location (approximate; wave_point() snaps to nearest sea cell)
    lat=37.631868,
    lon=26.095562,

    # Geometry, all "coming from" degrees
    facing=350,                      # bay opens north (cone points NNW in the map)
    window=50,                       # swell window 300-40, wraps through 0
    ideal_swell_dir=(340, 30),       # NNW to NNE, meltemi sector

    # Size and period (starting guesses, tune from real sessions)
    min_hs=1.0,
    max_hs=3.0,
    min_period=4.0,                  # meltemi wind sea is short and steep
    ideal_period=(5.0, 10.0),

    min_power_kw_m=5.0,      # below this: too weak
    ideal_power_kw_m=15.0,    # full energy score at or above this

    # Wind, relative to facing 350 (offshore blows from the south)
    offshore_dir=(140, 220),
    max_onshore_kn=30,               # meltemi IS onshore here, so the cap is high
    max_offshore_kn=20,
    max_crossshore_kn=30,

    break_type="beach/bay",
    notes="Works almost only on summer meltemi wind-sea. Wind and waves arrive together.",
)

SPOTS["liani_ammos"] = dict(
    name="Liani Ammos",
    region="Evia",                 # east coast of Evia, Aegean side near Aliveri/Klimaki
    country="Greece",

    # Location (beach at the head of the bay; wave_point() snaps to the nearest sea cell)
    lat=38.393910,
    lon=24.182784,

    # Geometry, all "coming from" degrees
    facing=27,                     # bay opens NNE (swell arrow NNE 27 on the forecast page)
    window=35,                     # swell window ~12-42 read off the map wedge, narrow bay mouth
    ideal_swell_dir=(15, 40),      # NNE, centre of the window

    # Size and period (starting guesses, tune from real sessions)
    min_hs=1.5,                    # model Hs is offshore; sheltered bay shows ~0.4-0.65x of it
    max_hs=4.0,                    # above this, closes out / too much
    min_period=4.0,                # Aegean northerly wind sea is short and steep
    ideal_period=(5.0, 10.0),

    min_power_kw_m=5.0,      # below this: too weak
    ideal_power_kw_m=10.0,    # full energy score at or above this

    # Wind, relative to facing 27 (offshore blows from the SSW, over the land)
    offshore_dir=(165, 250),
    max_onshore_kn=20,             # N/NE wind makes the waves here, but a gale turns it to mush
    max_offshore_kn=20,
    max_crossshore_kn=15,

    # Type
    break_type="beach/bay",
    notes="Bay open to the NNE on the Aegean side. Works on N/NNE wind-sea and swell with S/SW wind.",
)

SPOTS["davis"] = dict(
    name="Davis Beach",
    region="Attica",               # east coast, Artemida/Loutsa, Petalioi Gulf side
    country="Greece",

    # Location (from the map pin; wave_point() snaps to the nearest sea cell)
    lat=37.954763,
    lon=24.011061,

    # Geometry, all "coming from" degrees
    facing=25,                     # swell window centre, NNE (swell arrow NNE 19 on the forecast page)
    window=35,                     # swell window ~7-43 read off the map wedge, narrow (Evia/Andros shelter the rest)
    ideal_swell_dir=(10, 40),      # NNE

    # Size and period (starting guesses, tune from real sessions)
    min_hs=1.0,                    # nearest model cell is already inside the gulf, so a low floor
    max_hs=3.0,                    # above this, closes out / too much
    min_period=4.0,                # Aegean northerly wind sea is short and steep
    ideal_period=(5.0, 10.0),

    min_power_kw_m=5.0,      # below this: too weak
    ideal_power_kw_m=15.0,    # full energy score at or above this

    # Wind. The beach itself faces ~E/ENE (offshore blows from the WSW over the land), but the
    # engine uses `facing` (25) for onshore detection, so N-NE (the wave-making wind, really
    # cross-shore here) counts as onshore and gets a generous cap.
    offshore_dir=(210, 290),
    max_onshore_kn=22,             # N/NNE wind makes the waves here, but a gale turns it to mush
    max_offshore_kn=20,
    max_crossshore_kn=18,

    # Type
    break_type="beach/bay",
    notes="East-facing Attica beach, narrow NNE swell window. Works on N/NNE wind-sea and swell with W/SW wind.",
)

SPOTS["chorefto"] = dict(
    name="Chorefto",
    region="Pelion",               # east coast of the Pelion peninsula, Aegean side
    country="Greece",

    # Location (Wannasurf GPS for the beach just north of the village)
    lat=39.45435,
    lon=23.12218,

    # Geometry, all "coming from" degrees
    facing=55,                     # beach looks ENE/NE; mountains of Pelion behind it to the west
    window=50,                     # swell window ~5-105, open to the Aegean from NNE round to E
    ideal_swell_dir=(40, 85),      # ENE wind swell is what it mostly gets

    # Size and period (starting guesses, tune from real sessions)
    min_hs=1.2,                    # Wannasurf: starts working around 1.0-1.5 m
    max_hs=3.5,                    # holds up to 3 m+, nobody reports it bigger
    min_period=4.0,                # short-period Aegean wind swell
    ideal_period=(5.0, 10.0),

    min_power_kw_m=5.0,      # below this: too weak
    ideal_power_kw_m=15.0,    # full energy score at or above this

    # Wind, relative to facing 55 (SW is the best wind, blowing off the mountains)
    offshore_dir=(185, 275),
    max_onshore_kn=20,             # exposed beach: some wind makes the waves, a gale wrecks them
    max_offshore_kn=20,
    max_crossshore_kn=15,

    # Type
    break_type="beach",
    notes="Sloppy sand beach break, short-period ENE wind swell. Short rides, cross currents on the right.",
)

SPOTS["xania"] = dict(
    name="Xania",
    region="Crete",                # north coast, Chania side
    country="Greece",

    # Location (wave_point() snaps to the nearest sea cell)
    lat=35.512524,
    lon=23.993221,

    # Geometry, all "coming from" degrees
    facing=5,                      # beach looks N (coast runs E-W, sea to the north)
    window=50,                     # swell window ~315-55, open N, shaded by the headland to the W
    ideal_swell_dir=(330, 30),     # NNW to NNE, centre of the window

    # Size and period (starting guesses, tune from real sessions)
    min_hs=1.0,                    # model Hs is offshore, so keep the floor low and under-estimate
    max_hs=3.5,                    # open to the Cretan Sea, so it can handle some size
    min_period=4.0,                # northerly wind sea is short and steep
    ideal_period=(5.0, 10.0),

    min_power_kw_m=5.0,            # below this: too weak
    ideal_power_kw_m=10.0,         # full energy score at or above this

    # Wind, relative to facing 5 (offshore blows from the S/SW, over the land)
    offshore_dir=(150, 225),
    max_onshore_kn=18,             # N wind makes the waves, but a meltemi gale wrecks them
    max_offshore_kn=20,
    max_crossshore_kn=15,

    # Type
    break_type="beach",
    notes="North-facing Chania beach. Works on N/NNW wind-sea and swell with S/SW wind.",
)

SPOTS["falasarna"] = dict(
    name="Falasarna",
    region="Crete",                # far west coast, Chania prefecture
    country="Greece",

    # Location (wave_point() snaps to the nearest sea cell)
    lat=35.493964,
    lon=23.575371,

    # Geometry, all "coming from" degrees
    facing=275,                    # long N-S beach looks W (sea due west of the coast)
    window=50,                     # swell window ~225-325, Gramvousa headland shades the NNW, Cape Koutri the SSW
    ideal_swell_dir=(255, 305),    # WSW to NW, the usual Med swell lane

    # Size and period (starting guesses, tune from real sessions)
    min_hs=1.0,                    # model Hs is offshore, so keep the floor low and under-estimate
    max_hs=3.5,                    # open to the W, holds some size before it closes out
    min_period=4.0,                # short-fetch Med chop floor
    ideal_period=(6.0, 10.0),

    min_power_kw_m=5.0,            # below this: too weak
    ideal_power_kw_m=15.0,         # full energy score at or above this

    # Wind, relative to facing 275 (offshore blows from the E, over the land)
    offshore_dir=(50, 140),
    max_onshore_kn=12,             # W/NW wind is onshore here and gets messy fast (windsurf territory)
    max_offshore_kn=20,
    max_crossshore_kn=15,

    # Type
    break_type="beach",
    notes="Long exposed W-facing sand beach on Crete's west coast. Works on W/NW swell with E/SE wind.",
)

# TODO: tinos



# TODO: manual run to update spots in firestore/where ever 
# OR keep it hard coded json in proj???