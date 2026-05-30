using Highscore;

private void test_get_title () {
    assert_cmpstr (Highscore.Filename.get_title ("Game.ext"), EQ, "Game");
    assert_cmpstr (Highscore.Filename.get_title ("Game, The.ext"), EQ, "The Game");
    assert_cmpstr (Highscore.Filename.get_title ("Game, A (Europe).ext"), EQ, "A Game");
    assert_cmpstr (Highscore.Filename.get_title ("Game, An (E) [!].ext"), EQ, "An Game");
    assert_cmpstr (Highscore.Filename.get_title ("Game, The [!] (E).ext"), EQ, "The Game");
    assert_cmpstr (Highscore.Filename.get_title ("1234 - The Game (E).ext"), EQ, "The Game");
    assert_cmpstr (Highscore.Filename.get_title ("1234 - Game, The (E).ext"), EQ, "The Game");
    assert_cmpstr (Highscore.Filename.get_title ("6441 - Ape Maia, L' (Italy).ds"), EQ, "L'Ape Maia");
    assert_cmpstr (Highscore.Filename.get_title ("1627 - Simpsons, Die - Das Spiel (Germany).ds"), EQ, "Die Simpsons - Das Spiel");
    assert_cmpstr (Highscore.Filename.get_title ("4279 - Genio de las Palabras, El (Spain).ds"), EQ, "El Genio de las Palabras");
    assert_cmpstr (Highscore.Filename.get_title ("2774 - Mio Coach, Il - Arricchisco il Mio Inglese (Italy).ds"), EQ, "Il Mio Coach - Arricchisco il Mio Inglese");
    assert_cmpstr (Highscore.Filename.get_title ("1941 - Counter Attack (Japan).pce"), EQ, "1941 - Counter Attack");
}

void main (string[] args) {
    Test.init (ref args);

    Test.add_func ("/Highscore/utils/Filename/get_title", test_get_title);

    Test.run ();
}
