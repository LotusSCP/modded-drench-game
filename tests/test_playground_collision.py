import struct
import unittest
import zlib
from pathlib import Path


ROOT = Path(__file__).resolve().parents[1]
PLAYGROUND_LEVELS = (
    ROOT / "levels/level_playground_entry.lvl",
    ROOT / "levels/level_ofmap_playground_entry.lvl",
)
COLLISION_NAME = b"ofmap_playground_area_1_collision"


def read_playground_collision(path):
    raw = path.read_bytes()
    if not raw.startswith(b"DYNOSBIN"):
        raise AssertionError(f"{path.name} is not a DYNOS level")

    data = zlib.decompress(raw[16:])
    candidates = []
    start = 0
    while True:
        name = data.find(COLLISION_NAME, start)
        if name < 0:
            break
        start = name + len(COLLISION_NAME)
        collision = start + 4
        if collision + 4 <= len(data) and struct.unpack_from("<H", data, collision)[0] == 0x40:
            candidates.append(collision)

    if len(candidates) != 1:
        raise AssertionError(f"{path.name} should contain one Playground collision block")

    collision = candidates[0]
    vertex_count = struct.unpack_from("<H", data, collision + 2)[0]
    vertices_start = collision + 4
    vertices = [
        struct.unpack_from("<hhh", data, vertices_start + index * 6)
        for index in range(4)
    ]
    surface = vertices_start + vertex_count * 6
    surface_type, triangle_count = struct.unpack_from("<HH", data, surface)
    triangles = [
        struct.unpack_from("<HHH", data, surface + 4 + index * 6)
        for index in range(triangle_count)
    ]
    return data, surface, surface_type, triangles, vertices


class PlaygroundCollisionTests(unittest.TestCase):
    def test_starting_platform_collision_is_not_a_death_plane(self):
        expected_vertices = [
            (-2000, 0, -2000),
            (-2000, 0, 2000),
            (2000, 0, 2000),
            (2000, 0, -2000),
        ]

        for path in PLAYGROUND_LEVELS:
            with self.subTest(level=path.name):
                data, surface, surface_type, triangles, vertices = read_playground_collision(path)

                self.assertEqual(vertices, expected_vertices)
                self.assertEqual(surface_type, 0)
                self.assertEqual(triangles, [(0, 1, 2), (0, 2, 3)])

                regular_surface = surface + 4 + len(triangles) * 6
                regular_type, regular_count = struct.unpack_from("<HH", data, regular_surface)
                regular_triangles = [
                    struct.unpack_from("<HHH", data, regular_surface + 4 + index * 6)
                    for index in range(len(triangles))
                ]
                self.assertEqual(regular_type, 0)
                self.assertGreaterEqual(regular_count, len(triangles))
                self.assertEqual(regular_triangles, triangles)


if __name__ == "__main__":
    unittest.main()
