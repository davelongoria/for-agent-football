/// @desc objPlayerIndicator – Draw
if (!visible || carrier == noone) exit;
if (!sprite_exists(spr_circle)) exit;

draw_sprite_ext(
    spr_circle, image_index,
    x, y,
    base_scale, base_scale,
    0,
    c_white,
    base_alpha
);
