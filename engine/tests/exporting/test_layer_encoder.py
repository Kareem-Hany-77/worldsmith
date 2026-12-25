from worldsmith.exporting.layer_encoder import encode_ids, encode_numbers
from worldsmith.models.grid import Grid


def test_numbers_round_trip_within_half_a_step():
    g = Grid(3, 2)
    for i, v in enumerate((0.0, 0.1234, 0.5, 0.999, 1.0, 0.3333)):
        g.set(i % 3, i // 3, v)
    enc = encode_numbers(g, 1000)
    for i, raw in enumerate(enc["data"]):
        assert abs(raw / enc["scale"] - g.get(i % 3, i // 3)) <= 0.0005


def test_negative_values_and_whole_numbers():
    g = Grid(2, 1)
    g.set(0, 0, -12.34)
    g.set(1, 0, 25.0)
    enc = encode_numbers(g, 10)
    assert enc["data"] == [-123, 250]
    assert all(isinstance(v, int) for v in enc["data"])


def test_row_major_order():
    g = Grid(3, 2)
    g.set(2, 0, 7.0)
    g.set(0, 1, 9.0)
    assert encode_numbers(g, 1)["data"] == [0, 0, 7, 9, 0, 0]


def test_ids_follow_row_major_order():
    assert encode_ids(3, 2, lambda x, y: y * 10 + x) == [0, 1, 2, 10, 11, 12]
