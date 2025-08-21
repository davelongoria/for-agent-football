/// objTeamRosterEditor - Step Event

// --- Failsafe: make sure debounce exists ---
if (!variable_global_exists("input_eat_frames")) global.input_eat_frames = 0;

// --- Debounce: consume inputs for a couple frames after closing overlays ---
if (global.input_eat_frames > 0) {
    global.input_eat_frames--;
    exit;
}

// --- Overlay gate ---
if (!variable_global_exists("ui_overlay_active")) global.ui_overlay_active = false;
// Skip input if UI overlay is active
if (global.ui_overlay_active) exit;

// --- Navigation Inputs ---
if (keyboard_check_pressed(vk_down) || gamepad_button_check_pressed(0, gp_padd)) {
    if (active_row < array_length(grid_data) - 1) {
        active_row++;
    } else {
        active_row = -7; // Wrap back to top info section
    }
}

if (keyboard_check_pressed(vk_up) || gamepad_button_check_pressed(0, gp_padu)) {
    if (active_row > -7) {
        active_row--;
    } else {
        active_row = array_length(grid_data) - 1; // Wrap to bottom of roster
    }
}

// LEFT: allow jumping to portrait box from team info OR player rows when on first column
if (keyboard_check_pressed(vk_left) || gamepad_button_check_pressed(0, gp_padl)) {
    if (active_col == 0) {
        active_col = -1; // highlight portrait (logo on team row, portrait on player row)
    } else if (active_col > 0) {
        active_col--;
    }
}

// RIGHT: leave portrait box back to fields
if (keyboard_check_pressed(vk_right) || gamepad_button_check_pressed(0, gp_padr)) {
    if (active_col == -1) {
        active_col = 0; // Return focus from portrait to first field
    } else {
        active_col = min(active_col + 1, 5);
    }
}

var on_team_info     = (active_row < 0);
var on_player_row    = (active_row >= 0);
var portrait_focused = (active_col == -1);

// --- Helper: open portrait editor for current player row ---
function _open_portrait_editor_for_active_row() {
    if (active_row >= 0) {
        var row = grid_data[active_row];
        if (is_struct(row) && row.type == "player") {
            var p_index = row.index;

            // Hide (don't destroy) your modal dimmer while editor is open
            if (object_exists(objModalDimmer)) {
                with (objModalDimmer) visible = false;
            }

            if (!instance_exists(objPortraitEditor) && object_exists(objPortraitEditor)) {
                var ed = instance_create_layer(0, 0, "GUI", objPortraitEditor);
                ed.target_player_index = p_index;
                ed.start_category = 0;
                global.ui_overlay_active = true;
            }
        }
    }
}

// QUICK OPEN: X or Start opens the editor from ANY column on a PLAYER row
var _opened_editor_this_frame = false;
if (on_player_row && (gamepad_button_check_pressed(0, gp_face3) || gamepad_button_check_pressed(0, gp_start))) {
    _open_portrait_editor_for_active_row();
    _opened_editor_this_frame = true;
}

// TEAM: cycle team logo with shoulders while portrait box is selected
if (portrait_focused && on_team_info) {
    var shoulder_next = gamepad_button_check_pressed(0, gp_shoulderr);
    var shoulder_prev = gamepad_button_check_pressed(0, gp_shoulderl);

    if (shoulder_next || shoulder_prev) {
        if (ds_map_exists(global.team_info, self.teamname)) {
            var info_arr = global.team_info[? self.teamname];
            if (!is_array(info_arr)) { info_arr = ["", "", "", 0]; }
            if (array_length(info_arr) < 4) {
                var patched = array_create(4, 0);
                if (array_length(info_arr) >= 1) patched[0] = info_arr[0];
                if (array_length(info_arr) >= 2) patched[1] = info_arr[1];
                if (array_length(info_arr) >= 3) patched[2] = info_arr[2];
                patched[3] = 0;
                info_arr = patched;
            }

            var max_frames = 1;
            if (asset_get_index("sprBuiltInLogos") != -1) {
                max_frames = max(1, sprite_get_number(sprBuiltInLogos));
            }

            var li = info_arr[3];
            if (shoulder_next) li = (li + 1) mod max_frames;
            if (shoulder_prev) li = (li - 1 + max_frames) mod max_frames;

            info_arr[3] = li;
            global.team_info[? self.teamname] = info_arr; // write back
        }
    }
}

// PLAYER: LB/RB OR A on portrait box opens portrait editor
if (portrait_focused && on_player_row) {
    if (gamepad_button_check_pressed(0, gp_shoulderr) || gamepad_button_check_pressed(0, gp_shoulderl) || gamepad_button_check_pressed(0, gp_face1)) {
        _open_portrait_editor_for_active_row();
        _opened_editor_this_frame = true;
    }
}

// --- Field Editing (A) ---
// Guard: if an editor was opened this frame, don't also pop the keyboard
if (!_opened_editor_this_frame) {
    if ((keyboard_check_pressed(vk_enter) || gamepad_button_check_pressed(0, gp_face1)) && !global.ui_overlay_active) {
        if (active_col == -1) {
            // portrait box handled above (for player rows); for team row do nothing on A
            // (intentionally no-op so A doesn't flip the highlight)
        } else if (active_row < 0) {
            // Editing Team Info (Name/City/Abbr)
            var kb = instance_create_layer(0, 0, "GUI", objVirtualKeyboard);
            kb.target_row = active_row;
            kb.target_col = active_col;
            var info_index = -1 - active_row;
            switch (info_index) {
                case 0: kb.current_string = team_name; break;
                case 1: kb.current_string = team_city; break;
                case 2: kb.current_string = team_abbr; break;
            }
            kb.save_pending = false;
            global.ui_overlay_active = true;
        } else {
            // Editing Player Grid Data
            var kb2 = instance_create_layer(0, 0, "GUI", objVirtualKeyboard);
            kb2.target_row = active_row;
            kb2.target_col = active_col;
            kb2.current_string = grid_data[active_row].fields[active_col];
            kb2.save_pending = false;
            global.ui_overlay_active = true;
        }
    }
}

// --- Save Confirmation Popup (B) ---
if (keyboard_check_pressed(vk_space) || gamepad_button_check_pressed(0, gp_face2)) {
    if (!instance_exists(objExitConfirm)) {
        instance_create_layer(0, 0, "GUI", objExitConfirm);
        global.ui_overlay_active = true;
    }
}

// --- Scrolling Logic ---
var grid_visible_rows = floor((display_get_gui_height() - grid_offset_y - 280) / row_height);
scroll_y = max(0, active_row * row_height - (grid_visible_rows div 2) * row_height);

// --- Handle Virtual Keyboard Save ---
var kb_inst = instance_find(objVirtualKeyboard, 0);
if (instance_exists(kb_inst) && variable_instance_exists(kb_inst, "save_pending")) {
    if (kb_inst.save_pending) {
        if (kb_inst.target_row < 0) {
            // Update Team Info (local vars; persist on save)
            var info_index2 = -1 - kb_inst.target_row;
            switch (info_index2) {
                case 0: team_name = kb_inst.current_string; break;
                case 1: team_city = kb_inst.current_string; break;
                case 2: team_abbr = kb_inst.current_string; break;
            }
        } else {
            // Update Player Grid Data
            grid_data[kb_inst.target_row].fields[kb_inst.target_col] = kb_inst.current_string;
        }
        kb_inst.save_pending = false;
    }
}

// Keep active row position visually locked
scroll_y = max(0, active_row * row_height - (grid_visible_rows div 2) * row_height);
