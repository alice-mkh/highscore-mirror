using Highscore;

private void test_get_title () {
    assert_cmpstr (Highscore.Filename.get_title ("Game.ext"), EQ, "Game");
    assert_cmpstr (Highscore.Filename.get_title ("Game, The.ext"), EQ, "The Game");
    assert_cmpstr (Highscore.Filename.get_title ("Game, A (Europe).ext"), EQ, "A Game");
    assert_cmpstr (Highscore.Filename.get_title ("Game, An (E) [!].ext"), EQ, "An Game");
    assert_cmpstr (Highscore.Filename.get_title ("Game, The [!] (E).ext"), EQ, "The Game");
    assert_cmpstr (Highscore.Filename.get_title ("1234 - The Game (E).ext"), EQ, "The Game");
    assert_cmpstr (Highscore.Filename.get_title ("1234 - Game, The (E).ext"), EQ, "The Game");
    assert_cmpstr (Highscore.Filename.get_title ("1941 - Counter Attack (Japan).pce"), EQ, "1941 - Counter Attack");
}

void main (string[] args) {
    Test.init (ref args);

    Test.add_func ("/Highscore/utils/Filename/get_title", test_get_title);

    Test.run ();
}
