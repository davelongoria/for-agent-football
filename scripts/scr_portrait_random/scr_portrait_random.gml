/// @func scr_portrait_random([team_id], [shirt_index_override])
/// @desc Creates a random portrait. If team_id is provided, all players on that team
///       will share the same shirt color (cached). If shirt_index_override is provided,
///       that exact palette index is used for the shirt.
///
/// @param {real} [team_id=-1]               Optional team ID / key for caching
/// @param {real} [shirt_index_override=-1]  Optional explicit shirt palette index

function scr_portrait_random()
{
    var team_id = argument_count >= 1 ? argument0 : -1;
    var shirt_index_override = argument_count >= 2 ? argument1 : -1;

    // --- Ensure we have a cache map for per-team shirt color ---
    if (!variable_global_exists("team_shirt_color_cache"))
    {
        global.team_shirt_color_cache = ds_map_create();
    }

    var p = scr_portrait_default();

    // --- Skin linkage (head/nose/mouth use same skin tone) ---
    p.head.color  = irandom_range(0, array_length(global.PAL_SKIN) - 1);
    p.nose.color  = p.head.color;
    p.mouth.color = p.head.color;

    // --- Safe frame counts for optional sprites ---
    var _hair_frames   = max(1, sprite_exists(sprPortraitHair)     ? sprite_get_number(sprPortraitHair)     : 1);
    var _beard_frames  = max(1, sprite_exists(sprPortraitBeard)    ? sprite_get_number(sprPortraitBeard)    : 1);
    var _stache_frames = max(1, sprite_exists(sprPortraitMuStash)  ? sprite_get_number(sprPortraitMuStash)  : 1);
    var _glasses_frames= max(1, sprite_exists(sprPortraitGlasses)  ? sprite_get_number(sprPortraitGlasses)  : 1);
    var _jew_frames    = max(1, sprite_exists(sprPortraitJewelry)  ? sprite_get_number(sprPortraitJewelry)  : 1);

    // --- Hair / facial hair / accessories ---
    p.hair.frame = irandom(_hair_frames - 1);
    p.hair.color = irandom_range(0, array_length(global.PAL_HAIR) - 1);

    // 40% beard / 40% mustache, both match hair color
    if (irandom(9) < 4) { p.beard.frame = irandom(_beard_frames - 1);     p.beard.color    = p.hair.color; }
    if (irandom(9) < 4) { p.mustache.frame = irandom(_stache_frames - 1); p.mustache.color = p.hair.color; }

    // 15% glasses, 25% jewelry
    if (irandom(99) < 15) p.glasses.frame = irandom(_glasses_frames - 1);
    if (irandom(99) < 25)
    {
        p.jewelry.frame = irandom(_jew_frames - 1);
        p.jewelry.color = irandom_range(0, array_length(global.PAL_JEWEL) - 1);
    }

    // --- Shirt color: consistent per team (or forced override) ---
    var shirt_idx;

    if (shirt_index_override >= 0)
    {
        // Use explicit index if supplied
        shirt_idx = clamp(shirt_index_override, 0, array_length(global.PAL_SHIRT) - 1);
    }
    else if (team_id != -1)
    {
        // Use cached team shirt color if present, otherwise pick & store
        if (ds_map_exists(global.team_shirt_color_cache, team_id))
        {
            shirt_idx = global.team_shirt_color_cache[? team_id];
        }
        else
        {
            shirt_idx = irandom_range(0, array_length(global.PAL_SHIRT) - 1);
            global.team_shirt_color_cache[? team_id] = shirt_idx;
        }
    }
    else
    {
        // No team context—just random
        shirt_idx = irandom_range(0, array_length(global.PAL_SHIRT) - 1);
    }

    p.shirt.color = shirt_idx;

    return p;
}
