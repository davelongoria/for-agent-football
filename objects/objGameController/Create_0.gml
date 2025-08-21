// window_set_fullscreen(true);
 // remember which game-pad is active
gamepad_index = gamepad_is_connected(0) ? 0 : -1;
dummy = objMenuPause;

if (!instance_exists(objPlayerIndicator)) {
    instance_create_layer(0, 0, "Instances", objPlayerIndicator);
}
