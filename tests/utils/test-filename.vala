using Highscore;

private void test_get_title () {
    assert_cmpstr (Highscore.Filename.get_title ("Game, The.ext"), EQ, "Game, The");
    assert_cmpstr (Highscore.Filename.get_title ("Game, The (Europe).ext"), EQ, "Game, The");
    assert_cmpstr (Highscore.Filename.get_title ("Game, The (E) [!].ext"), EQ, "Game, The");
    assert_cmpstr (Highscore.Filename.get_title ("Game, The [!] (E).ext"), EQ, "Game, The");
    assert_cmpstr (Highscore.Filename.get_title ("1234 - The Game (E).ext"), EQ, "The Game");
    assert_cmpstr (Highscore.Filename.get_title ("1941 - Counter Attack (Japan).pce"), EQ, "1941 - Counter Attack");
}

void main (string[] args) {
    Test.init (ref args);

    Test.add_func ("/Highscore/utils/Filename/get_title", test_get_title);

    Test.run ();
}
