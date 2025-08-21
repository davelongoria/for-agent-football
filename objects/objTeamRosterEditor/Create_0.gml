//////////////////////////////////////////////////////////////////////////////
// objTeamRosterEditor – Create Event  (FULL, UPDATED with portrait ensure)
//////////////////////////////////////////////////////////////////////////////

depth = -10001;

//--------------------------------------------------
// 1. Default globals for header strings
//--------------------------------------------------
if (!variable_global_exists("team_name")) global.team_name = "DEFAULT";
if (!variable_global_exists("team_city")) global.team_city = "City";
if (!variable_global_exists("team_abbr")) global.team_abbr = "DEF";

team_name  = global.team_name;
team_city  = global.team_city;
team_abbr  = global.team_abbr;

//--------------------------------------------------
// 2. Overlay flag
//--------------------------------------------------
if (!variable_global_exists("ui_overlay_active"))
    global.ui_overlay_active = false;

//--------------------------------------------------
// 3. Layout & navigation vars
//--------------------------------------------------
grid_offset_y = 200;
scroll_col    = 0;

row_height    = 40;
col_positions = [100, 400, 600, 720, 840, 960];
scroll_y      = 0;

active_row  = 0;
active_col  = 0;
is_editing  = false;
is_dragging = false;

//--------------------------------------------------
// 4. Ensure data structures exist
//--------------------------------------------------
if (!variable_global_exists("team_info")) global.team_info = ds_map_create();
if (!variable_global_exists("teams"))     global.teams     = ds_map_create();
if (!variable_global_exists("roster_editor_data"))
    global.roster_editor_data = [];

//--------------------------------------------------
// 5. Determine team to edit
//--------------------------------------------------
var teamname = (variable_global_exists("team_to_edit"))
             ? global.team_to_edit
             : "TEMPLATE";
self.teamname = teamname; // <— keep around for Draw/Step access

//--------------------------------------------------
// 6. Build grid_data array
//--------------------------------------------------
grid_data = [];

// ----- Header row -----
// info_arr = [ Name, City, Abbr, LogoIndex ]
var info_arr;
if (ds_map_exists(global.team_info, teamname))
    info_arr = global.team_info[? teamname];
else {
    info_arr = ["", "", "", 0];
    global.team_info[? teamname] = info_arr;
}

// make sure info_arr has 4 entries
if (array_length(info_arr) < 4) {
    var patched = array_create(4, 0);
    patched[0] = (array_length(info_arr) > 0) ? info_arr[0] : "";
    patched[1] = (array_length(info_arr) > 1) ? info_arr[1] : "";
    patched[2] = (array_length(info_arr) > 2) ? info_arr[2] : "";
    patched[3] = 0;
    info_arr = patched;
    global.team_info[? teamname] = info_arr;
}

array_push(grid_data,
    { type:"info", group:"TEAM",
      fields:[ info_arr[0], info_arr[1], info_arr[2] ] }
);

//--------------------------------------------------
// 6B. Ensure every player in roster_editor_data has a *valid* portrait struct
//--------------------------------------------------
for (var i_fix = 0; i_fix < array_length(global.roster_editor_data); i_fix++) {
    var _pl = global.roster_editor_data[i_fix];

    // If it's not a struct, convert it to a default player struct
    if (!is_struct(_pl)) {
        _pl = {
            name:"UNKNOWN",
            pos :"UNK",
            speed:0,
            agility:0,
            tackle:0,
            durability:0,
            portrait: scr_portrait_random()
        };
        global.roster_editor_data[i_fix] = _pl;
    }

    // Ensure basic player vars exist
    if (!variable_struct_exists(_pl,"pos")) _pl.pos = "UNK";

    // Ensure portrait exists AND has all parts
    if (!variable_struct_exists(_pl,"portrait") || is_undefined(_pl.portrait)) {
        _pl.portrait = scr_portrait_random();
    } else {
        _pl.portrait = scr_portrait_ensure(_pl.portrait);
    }
}

//--------------------------------------------------
// 6C. Player rows grouped by position
//--------------------------------------------------
var position_groups = ["QB","RB","FB","WR","TE",
                       "OL","DL","LB","CB","S","K","P","LS"];

for (var g = 0; g < array_length(position_groups); g++)
{
    var group = position_groups[g];

    for (var i = 0; i < array_length(global.roster_editor_data); i++)
    {
        var p = global.roster_editor_data[i];

        // --------- grouping logic ---------
        var match = false;
        if (group == "S")        match = (p.pos == "FS" || p.pos == "SS");
        else if (group == "DL")  match = (p.pos == "DT" || p.pos == "DE");
        else if (group == "OL")  match = (string_pos("OL", p.pos) > 0);
        else                     match = (p.pos == group);

        if (match)
        {
            array_push(grid_data,
                { type:"player", group:group, index:i,
                  fields:[
                    p.name,
                    p.pos,
                    string(p.speed),
                    string(p.agility),
                    string(p.tackle),
                    string(p.durability)
                  ]
                });
        }
    }
}

//--------------------------------------------------
// 7. Flag overlay active
//--------------------------------------------------
global.roster_editor_active = true;
