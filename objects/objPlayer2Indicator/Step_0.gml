/// @desc objPlayerIndicator – Step

// 1) Follow whoever currently has the ball (instance ID)
if (instance_exists(global.player_has_ball)) {
    carrier = global.player_has_ball;
    visible = true;
} else {
    carrier = noone;
    visible = false;
    exit;
}

// 2) Position at the carrier's feet
var sh = carrier.sprite_height;
var oy = carrier.sprite_yoffset;
foot_y_offset = max(0, sh - oy);
var lift = 2;

var tx = carrier.x;
var ty = carrier.y + foot_y_offset - lift;

x += (tx - x) * follow_lag;
y += (ty - y) * follow_lag;

// 3) Keep it drawn behind the carrier
depth = carrier.depth + 1;
//image_speed = sprite_get_speed(spr_circle);