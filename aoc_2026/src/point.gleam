pub type Point {
  Point(x: Int, y: Int)
}

pub fn add(a: Point, b: Point) {
  Point(a.x + b.x, a.y + b.y)
}
