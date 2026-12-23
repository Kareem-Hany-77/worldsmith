from worldsmith.core.rng import WorldRNG
from worldsmith.services.noise import ValueNoise2D, fractal_noise


def test_noise_is_deterministic():
    a = ValueNoise2D(WorldRNG("s").child("terrain"))
    b = ValueNoise2D(WorldRNG("s").child("terrain"))
    assert a.sample(3.3, 7.1) == b.sample(3.3, 7.1)


def test_noise_values_in_range():
    n = ValueNoise2D(WorldRNG(1))
    for i in range(200):
        assert 0.0 <= n.sample(i * 0.37, i * 0.91) <= 1.0


def test_noise_is_smooth():
    n = ValueNoise2D(WorldRNG(2))
    assert abs(n.sample(5.00, 5.00) - n.sample(5.001, 5.00)) < 0.01


def test_fractal_noise_in_range():
    n = ValueNoise2D(WorldRNG(3))
    for i in range(100):
        assert 0.0 <= fractal_noise(n, i * 0.3, i * 0.7) <= 1.0
