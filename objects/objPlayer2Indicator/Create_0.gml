/// @desc objPlayerIndicator – Create
spr_circle = sprPlayer2Circle; // circle sprite (origin = middle-center)
base_alpha = 0.85;
base_scale = 1.00;

follow_lag    = .95;
carrier       = noone;
foot_y_offset = 0;
//image_speed = 19; // play at full sprite speed
image_speed = sprite_get_speed(spr_circle);

// draw behind players
depth = 1000;
