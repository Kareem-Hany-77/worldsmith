from worldsmith.models.realm import Realm, smoothstep


def make(decline=200):
    return Realm(0, "Test", "#ffffff", (1, 1), founded=100, rise=100, plateau=200, decline=decline, reach_max=10.0)


def test_smoothstep_ends_and_middle():
    assert smoothstep(0) == 0
    assert smoothstep(1) == 1
    assert smoothstep(0.5) == 0.5
    assert smoothstep(-5) == 0 and smoothstep(9) == 1


def test_no_power_before_founding():
    assert make().power_at(100) == 0
    assert make().power_at(0) == 0


def test_power_rises_holds_and_falls():
    r = make()
    assert 0 < r.power_at(150) < 1
    assert r.power_at(200) == 1  # end of the rise
    assert r.power_at(350) == 1  # still on the plateau
    assert 0 < r.power_at(450) < 1  # declining
    assert r.power_at(599) < 0.01  # almost gone
    assert r.fell == 600  # 100 + 100 + 200 + 200


def test_power_is_zero_after_the_fall():
    assert make().power_at(700) == 0


def test_a_survivor_never_declines():
    r = make(decline=None)
    assert r.fell is None
    assert r.power_at(5000) == 1


def test_reach_is_power_times_reach_max():
    assert make().reach_at(200) == 10.0
