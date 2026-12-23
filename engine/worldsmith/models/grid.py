class Grid:
    """A 2D grid of float values, indexed as data[y][x]."""

    def __init__(self, width: int, height: int, fill: float = 0.0):
        if width <= 0 or height <= 0:
            raise ValueError("width and height must be positive")
        self.width = width
        self.height = height
        self.data = [[fill] * width for _ in range(height)]

    def in_bounds(self, x: int, y: int) -> bool:
        return 0 <= x < self.width and 0 <= y < self.height

    def get(self, x: int, y: int) -> float:
        return self.data[y][x]

    def set(self, x: int, y: int, value: float) -> None:
        self.data[y][x] = value

    def min(self) -> float:
        return min(min(row) for row in self.data)

    def max(self) -> float:
        return max(max(row) for row in self.data)

    def mean(self) -> float:
        return sum(sum(row) for row in self.data) / (self.width * self.height)

    def normalize(self) -> None:
        """Stretch values so the lowest is 0.0 and the highest is 1.0."""
        low, high = self.min(), self.max()
        span = high - low
        if span == 0:
            return
        self.data = [[(v - low) / span for v in row] for row in self.data]
