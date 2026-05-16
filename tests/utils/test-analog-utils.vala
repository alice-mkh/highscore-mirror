using Highscore;

private void test_is_pointing_at_direction () {
    // Cardinals
    assert_false (AnalogUtils.is_pointing_at_direction (0, Math.PI / 4.0, UP));
    assert_false (AnalogUtils.is_pointing_at_direction (0, Math.PI / 4.0, DOWN));
    assert_false (AnalogUtils.is_pointing_at_direction (0, Math.PI / 4.0, LEFT));
    assert_true  (AnalogUtils.is_pointing_at_direction (0, Math.PI / 4.0, RIGHT));

    assert_false (AnalogUtils.is_pointing_at_direction (Math.PI / 2.0, Math.PI / 4.0, UP));
    assert_true  (AnalogUtils.is_pointing_at_direction (Math.PI / 2.0, Math.PI / 4.0, DOWN));
    assert_false (AnalogUtils.is_pointing_at_direction (Math.PI / 2.0, Math.PI / 4.0, LEFT));
    assert_false (AnalogUtils.is_pointing_at_direction (Math.PI / 2.0, Math.PI / 4.0, RIGHT));

    assert_true  (AnalogUtils.is_pointing_at_direction (-Math.PI / 2.0, Math.PI / 4.0, UP));
    assert_false (AnalogUtils.is_pointing_at_direction (-Math.PI / 2.0, Math.PI / 4.0, DOWN));
    assert_false (AnalogUtils.is_pointing_at_direction (-Math.PI / 2.0, Math.PI / 4.0, LEFT));
    assert_false (AnalogUtils.is_pointing_at_direction (-Math.PI / 2.0, Math.PI / 4.0, RIGHT));

    assert_false (AnalogUtils.is_pointing_at_direction (Math.PI, Math.PI / 4.0, UP));
    assert_false (AnalogUtils.is_pointing_at_direction (Math.PI, Math.PI / 4.0, DOWN));
    assert_true  (AnalogUtils.is_pointing_at_direction (Math.PI, Math.PI / 4.0, LEFT));
    assert_false (AnalogUtils.is_pointing_at_direction (Math.PI, Math.PI / 4.0, RIGHT));

    // Diagonals
    assert_false (AnalogUtils.is_pointing_at_direction (Math.PI / 4.0, Math.PI / 4.0, UP));
    assert_true  (AnalogUtils.is_pointing_at_direction (Math.PI / 4.0, Math.PI / 4.0, DOWN));
    assert_false (AnalogUtils.is_pointing_at_direction (Math.PI / 4.0, Math.PI / 4.0, LEFT));
    assert_true  (AnalogUtils.is_pointing_at_direction (Math.PI / 4.0, Math.PI / 4.0, RIGHT));

    // Mostly diagonals
    assert_false (AnalogUtils.is_pointing_at_direction (Math.PI / 3.0, Math.PI / 4.0, UP));
    assert_true  (AnalogUtils.is_pointing_at_direction (Math.PI / 3.0, Math.PI / 4.0, DOWN));
    assert_false (AnalogUtils.is_pointing_at_direction (Math.PI / 3.0, Math.PI / 4.0, LEFT));
    assert_true  (AnalogUtils.is_pointing_at_direction (Math.PI / 3.0, Math.PI / 4.0, RIGHT));

    assert_false (AnalogUtils.is_pointing_at_direction (Math.PI / 6.0, Math.PI / 4.0, UP));
    assert_true  (AnalogUtils.is_pointing_at_direction (Math.PI / 6.0, Math.PI / 4.0, DOWN));
    assert_false (AnalogUtils.is_pointing_at_direction (Math.PI / 6.0, Math.PI / 4.0, LEFT));
    assert_true  (AnalogUtils.is_pointing_at_direction (Math.PI / 6.0, Math.PI / 4.0, RIGHT));
}

private void test_find_closest_direction () {
    assert_cmpint (AnalogUtils.find_closest_direction (0),              EQ, InputDirection.RIGHT);
    assert_cmpint (AnalogUtils.find_closest_direction (Math.PI / 2.0),  EQ, InputDirection.DOWN);
    assert_cmpint (AnalogUtils.find_closest_direction (Math.PI),        EQ, InputDirection.LEFT);
    assert_cmpint (AnalogUtils.find_closest_direction (-Math.PI / 2.0), EQ, InputDirection.UP);
}

void main (string[] args) {
    Test.init (ref args);

    Test.add_func ("/Highscore/utils/AnalogUtils/is_pointing_at_direction", test_is_pointing_at_direction);
    Test.add_func ("/Highscore/utils/AnalogUtils/find_closest_direction", test_find_closest_direction);

    Test.run ();
}
