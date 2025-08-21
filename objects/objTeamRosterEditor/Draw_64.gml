/// objTeamRosterEditor - Draw GUI Event

// Skip Drawing if UI Overlay is Active
if (global.ui_overlay_active) exit;

var start_y = grid_offset_y;
var col_offset = scroll_col;

// === Portrait / Team Logo box ===
draw_set_font(fntRosterLarge);
draw_set_color(c_white);
draw_set_halign(fa_left);
draw_set_valign(fa_top);

var portrait_x = 90;
var portrait_y = 40;
var portrait_scale = 1.0;

// Determine context: team row vs player row
var on_team_info = (active_row < 0);

if (on_team_info) {
    // TEAM INFO SELECTED → show team logo
    var info_arr = global.team_info[? self.teamname];
    var logo_index = 0;
    if (is_array(info_arr) && array_length(info_arr) >= 4) logo_index = info_arr[3];

    if (sprite_exists(sprBuiltInLogos))
        draw_sprite(sprBuiltInLogos, clamp(logo_index, 0, sprite_get_number(sprBuiltInLogos)-1), portrait_x, portrait_y);
    else
        draw_text(portrait_x, portrait_y, "No Logo");
}
else {
    // PLAYER ROW SELECTED → show player portrait
    var row = grid_data[active_row];
    if (is_struct(row) && row.type == "player") {
        var p_index = row.index;
        if (p_index >= 0 && p_index < array_length(global.roster_editor_data)) {
            var player = global.roster_editor_data[p_index];
            if (is_struct(player) && variable_struct_exists(player, "portrait") && !is_undefined(player.portrait)) {
                scr_draw_player_portrait(player.portrait, portrait_x, portrait_y, portrait_scale);
            } else {
                // fallback
                var temp_portrait = scr_portrait_default();
                scr_draw_player_portrait(temp_portrait, portrait_x, portrait_y, portrait_scale);
            }
        }
    } else {
        draw_text(portrait_x, portrait_y, "No Player");
    }
}

// Yellow outline when portrait box is selected
if (active_col == -1) {
    // If you want perfect outline size, use a fixed box; otherwise grab sprite sizes when team logo is shown
    var box_w = 192; // tweak to your portrait art
    var box_h = 192;
    if (on_team_info && sprite_exists(sprBuiltInLogos)) {
        box_w = sprite_get_width(sprBuiltInLogos);
        box_h = sprite_get_height(sprBuiltInLogos);
    }
    draw_set_color(c_yellow);
    draw_rectangle(portrait_x - 2, portrait_y - 2, portrait_x + box_w + 2, portrait_y + box_h + 2, false);
}

// === Player Info Section to the Right of Portrait ===
var info_x_start = portrait_x + 400 + (sprite_exists(sprBuiltInLogos) ? 0 : 0);
var info_y = 40;
var info_labels = ["TEAM NAME:", "CITY:", "ABBR:", "College:", "Yrs Pro:", "Ht/Wt:", "Age:"];
var info_values = [team_name, team_city, team_abbr, "N/A", "N/A", "N/A", "N/A"];

for (var i = 0; i < array_length(info_labels); i++) {
    var is_active_field = (active_row == -1 - i && active_col != -1);
    draw_set_color(is_active_field ? c_yellow : c_white);
    draw_text(info_x_start, info_y + i * 40, info_labels[i] + " " + info_values[i]);
}

// === Field labels (fixed header) ===
var field_label_y = grid_offset_y + 200;
var labels = ["POS", "SPD", "STR", "AGI", "POW", "DUR"];
for (var col = 0; col < array_length(labels); col++) {
    draw_set_color(c_white);
    draw_text(col_positions[col], field_label_y, labels[col]);
}

var grid_visible_rows = floor((display_get_gui_height() - field_label_y - 80) / row_height);
var base_row = clamp(active_row, 0, array_length(grid_data) - 1);

// Adjust scrolling so active_row stays centered
var visual_row_y = field_label_y + row_height * (grid_visible_rows div 2);
var scroll_offset = (base_row * row_height) - (visual_row_y - (field_label_y + row_height));

var row_y = field_label_y + row_height;

for (var i = 0; i < array_length(grid_data); i++) {
    var y_pos = row_y - scroll_offset;
    if (y_pos < field_label_y + row_height || y_pos > display_get_gui_height() - 40) {
        row_y += row_height;
        continue;
    }

    var is_active_row = (i == active_row);
    var row = grid_data[i];

    if (i == 0 && row.type == "info") {
        for (var col = 0; col < 3; col++) {
            var is_active_field = is_active_row && (col == active_col);
            draw_set_color(is_active_field ? c_yellow : c_white);
            draw_text(col_positions[col], y_pos, row.fields[col]);
        }
        row_y += row_height;
        continue;
    }

    if (row.type == "player") {
        var scale_factor = (is_dragging && is_active_row) ? 1.1 : 1;

        for (var col = 0; col < 6; col++) {
            var actual_col = col + col_offset;
            if (actual_col >= array_length(row.fields)) break;
            var is_active_field = is_active_row && (col == active_col);
            draw_set_color(is_active_field ? c_yellow : c_white);
            draw_text_transformed(col_positions[col], y_pos, row.fields[actual_col], scale_factor, scale_factor, 0);
        }
    }
    row_y += row_height;
}

// === Instructions ===
draw_set_color(c_white);
draw_set_halign(fa_center);
draw_text(display_get_gui_width()/2, display_get_gui_height() - 40,
    "D-Pad/Stick: Move  | A: Edit  | LB/RB: Portrait or Logo  | Start: Save  | B: Backspace");
