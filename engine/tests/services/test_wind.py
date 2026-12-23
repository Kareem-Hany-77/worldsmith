from worldsmith.services.wind import wind_direction


def test_trade_winds_blow_west():
    assert wind_direction(0.0) == -1
    assert wind_direction(0.2) == -1


def test_westerlies_blow_east():
    assert wind_direction(0.5) == 1


def test_polar_easterlies_blow_west():
    assert wind_direction(0.9) == -1
