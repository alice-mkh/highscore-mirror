using Highscore;

private inline void test_time_span (int days, int hours, int minutes, int seconds, string str) {
    var span = days    * TimeSpan.DAY +
               hours   * TimeSpan.HOUR +
               minutes * TimeSpan.MINUTE +
               seconds * TimeSpan.SECOND;

    assert_cmpstr (TimeUtils.format_time_span (span), EQ, str);
}

private void test_format_time_span () {
    test_time_span (0, 0, 0, 0, "Never");

    test_time_span (0, 0, 0, 1,  "Less than a minute");
    test_time_span (0, 0, 0, 59, "Less than a minute");

    test_time_span (0, 0, 1, 0,  "1 minute");
    test_time_span (0, 0, 1, 59, "1 minute");

    test_time_span (0, 0, 59, 59, "59 minutes");

    test_time_span (0, 1, 0,  0, "1 hour");
    test_time_span (0, 1, 30, 0, "1 hour, 30 minutes");

    test_time_span (10, 0, 0, 0, "240 hours");
}

void main (string[] args) {
    Test.init (ref args);

    Test.add_func ("/Highscore/utils/TimeUtils/format_time_span", test_format_time_span);

    Test.run ();
}
