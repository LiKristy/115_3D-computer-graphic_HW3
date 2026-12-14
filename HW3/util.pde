public void CGLine(float x1, float y1, float x2, float y2) {
    stroke(0);
    line(x1, y1, x2, y2);
}

public boolean outOfBoundary(float x, float y) {
    if (x < 0 || x >= width || y < 0 || y >= height)
        return true;
    return false;
}

public void drawPoint(float x, float y, color c) {
    int index = (int) y * width + (int) x;
    if (outOfBoundary(x, y))
        return;
    pixels[index] = c;
}

public float distance(Vector3 a, Vector3 b) {
    Vector3 c = a.sub(b);
    return sqrt(Vector3.dot(c, c));
}

boolean pnpoly(float x, float y, Vector3[] vertexes) {
    boolean inside = false;
    int n = vertexes.length;
    for (int i = 0, j = n - 1; i < n; j = i++) {
        float xi = vertexes[i].x, yi = vertexes[i].y;
        float xj = vertexes[j].x, yj = vertexes[j].y;
        if (((yi > y) != (yj > y)) &&
            (x < (xj - xi) * (y - yi) / (yj - yi) + xi)) {
            inside = !inside;
        }
    }
    return inside;
}

public Vector3[] findBoundBox(Vector3[] v) {
    float minX = Float.MAX_VALUE, minY = Float.MAX_VALUE;
    float maxX = -Float.MAX_VALUE, maxY = -Float.MAX_VALUE;
    for (int i = 0; i < v.length; i++) {
        minX = min(minX, v[i].x);
        minY = min(minY, v[i].y);
        maxX = max(maxX, v[i].x);
        maxY = max(maxY, v[i].y);
    }
    Vector3 recordminV = new Vector3(minX, minY, 0);
    Vector3 recordmaxV = new Vector3(maxX, maxY, 0);
    Vector3[] result = { recordminV, recordmaxV };
    return result;
}
float cross2(Vector3 a, Vector3 b, Vector3 p) {
    return (b.x - a.x) * (p.y - a.y) - (b.y - a.y) * (p.x - a.x);
}

// Intersection of segment s-e with infinite line a-b
Vector3 lineIntersect(Vector3 s, Vector3 e, Vector3 a, Vector3 b) {
    float ds = cross2(a, b, s);
    float de = cross2(a, b, e);
    float t = ds / (ds - de);
    return new Vector3(s.x + (e.x - s.x) * t, s.y + (e.y - s.y) * t, 0);
}
public Vector3[] Sutherland_Hodgman_algorithm(Vector3[] points, Vector3[] boundary) {
    ArrayList<Vector3> input = new ArrayList<Vector3>();
    ArrayList<Vector3> output = new ArrayList<Vector3>();
    for (int i = 0; i < points.length; i += 1) {
        input.add(points[i]);
    }
    float area = 0;
    for (int i = 0; i < boundary.length; i++) {
        Vector3 p = boundary[i], q = boundary[(i + 1) % boundary.length];
        area += p.x * q.y - q.x * p.y;
    }
    float sign = area >= 0 ? 1 : -1;

    for (int i = 0; i < boundary.length; i++) {
        Vector3 a = boundary[i];
        Vector3 b = boundary[(i + 1) % boundary.length];
        output = new ArrayList<Vector3>();
        int n = input.size();
        for (int j = 0; j < n; j++) {
            Vector3 cur = input.get(j);
            Vector3 prev = input.get((j + n - 1) % n);
            boolean curIn  = sign * cross2(a, b, cur)  >= 0;
            boolean prevIn = sign * cross2(a, b, prev) >= 0;
            if (curIn) {
                if (!prevIn) output.add(lineIntersect(prev, cur, a, b));
                output.add(cur);
            } else if (prevIn) {
                output.add(lineIntersect(prev, cur, a, b));
            }
        }
        input = output;
        if (input.size() == 0) break;
    }

    output = input;
    Vector3[] result = new Vector3[output.size()];
    for (int i = 0; i < result.length; i += 1) {
        result[i] = output.get(i);
    }
    return result;
}

public float getDepth(float x, float y, Vector3[] vertex) {
    // TODO HW3
    // You need to calculate the depth (z) in the triangle (vertex) based on the
    // positions x and y. and return the z value;
    // Barycentric interpolation in screen (NDC) space. z_ndc is affine in
    // screen space, so linear interpolation of z is exact here.
    Vector3 A = vertex[0], B = vertex[1], C = vertex[2];
    float det = (B.y - C.y) * (A.x - C.x) + (C.x - B.x) * (A.y - C.y);
    if (abs(det) < 1e-12) return min(A.z, min(B.z, C.z)); // degenerate triangle
    float w0 = ((B.y - C.y) * (x - C.x) + (C.x - B.x) * (y - C.y)) / det;
    float w1 = ((C.y - A.y) * (x - C.x) + (A.x - C.x) * (y - C.y)) / det;
    float w2 = 1.0 - w0 - w1;
    return w0 * A.z + w1 * B.z + w2 * C.z;
}

float[] barycentric(Vector3 P, Vector4[] verts) {

    Vector3 A = verts[0].homogenized();
    Vector3 B = verts[1].homogenized();
    Vector3 C = verts[2].homogenized();

    // TODO HW4
    // Calculate the barycentric coordinates of point P in the triangle verts using
    // the barycentric coordinate system.

    float[] result = { 0.0, 0.0, 0.0 };

    return result;
}
