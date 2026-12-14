public class GameObject {
    Transform transform;
    Mesh mesh;
    String name;
    Shader shader;

    GameObject() {
        transform = new Transform();
    }

    GameObject(String fname) {
        transform = new Transform();
        setMesh(fname);
        String[] sn = fname.split("\\\\");
        name = sn[sn.length - 1].substring(0, sn[sn.length - 1].length() - 4);
        shader = new Shader(new DepthVertexShader(), new DepthFragmentShader());
    }

    void reset() {
        transform.position.setZero();
        transform.rotation.setZero();
        transform.scale.setOnes();
    }

    void setMesh(String fname) {
        mesh = new Mesh(fname);
    }

    void Draw() {
        Matrix4 MVP = main_camera.Matrix().mult(localToWorld());
        for (int i=0; i<mesh.triangles.size(); i++) {
            Triangle triangle = mesh.triangles.get(i);
            Vector3[] position = triangle.verts;
            Vector4[] gl_Position = shader.vertex.main(new Object[]{position}, new Object[]{MVP});
            Vector3[] s_Position = new Vector3[3];
            for (int j = 0; j<gl_Position.length; j++) {
                s_Position[j] = gl_Position[j].homogenized();
            }
            Vector3[] boundbox = findBoundBox(s_Position);
            float minX = map(min( max(boundbox[0].x, -1.0 ), 1.0), -1.0, 1.0, 0.0, renderer_size.z - renderer_size.x);
            float maxX = map(min( max(boundbox[1].x, -1.0 ), 1.0), -1.0, 1.0, 0.0, renderer_size.z - renderer_size.x);
            float minY = map(min( max(boundbox[0].y, -1.0 ), 1.0), -1.0, 1.0, 0.0, renderer_size.w - renderer_size.y);
            float maxY = map(min( max(boundbox[1].y, -1.0 ), 1.0), -1.0, 1.0, 0.0, renderer_size.w - renderer_size.y);
            
            for (int y = int(minY); y < maxY; y++) {
                for (int x = int(minX); x < maxX; x++) {
                    float rx=map(x, 0.0 , renderer_size.z - renderer_size.x, -1, 1);
                    float ry=map(y, 0.0, renderer_size.w - renderer_size.y, -1, 1);
                    if (!pnpoly(rx, ry, s_Position)) continue;
                    int index = y * int(renderer_size.z - renderer_size.x) + x;
                    
                    float z = getDepth(rx, ry, s_Position );
                    Vector4 c = shader.fragment.main(new Object[]{new Vector3(rx, ry, z)});
                    
                    if (GH_DEPTH[index] > z) {
                        GH_DEPTH[index] = z;
                        renderBuffer.pixels[index] = color(c.x * 255, c.y*255, c.z*255);
                    }
                }
            }
        }        
        update();
    }

    void update() {
    }

    void debugDraw() {
        Matrix4 MVP = main_camera.Matrix().mult(localToWorld());
        for (int i = 0; i < mesh.triangles.size(); i++) {
            Triangle triangle = mesh.triangles.get(i);

            // clip-space positions (x, y, z, w)
            float[][] clip = new float[3][4];
            for (int j = 0; j < 3; j++) {
                Vector4 p = MVP.mult(triangle.verts[j].getVector4(1.0));
                clip[j][0] = p.x; clip[j][1] = p.y; clip[j][2] = p.z; clip[j][3] = p.w;
            }

            // Backculling: sign of det[x y w] equals the screen-space winding
            // (counter-clockwise = front face). Cull faces that point away.
            float det = clip[0][0] * (clip[1][1] * clip[2][3] - clip[2][1] * clip[1][3])
                      - clip[0][1] * (clip[1][0] * clip[2][3] - clip[2][0] * clip[1][3])
                      + clip[0][3] * (clip[1][0] * clip[2][1] - clip[2][0] * clip[1][1]);
            if (det <= 0) continue;

            drawClippedLine(clip[0], clip[1]);
            drawClippedLine(clip[1], clip[2]);
            drawClippedLine(clip[2], clip[0]);
        }
    }
        void drawClippedLine(float[] a, float[] b) {
        float t0 = 0.0, t1 = 1.0;
        for (int k = 0; k < 6; k++) {
            int axis = k / 2;
            float sign = (k % 2 == 0) ? 1.0 : -1.0;
            // inside when  w + sign*coord >= 0
            float da = a[3] + sign * a[axis];
            float db = b[3] + sign * b[axis];
            if (da < 0 && db < 0) return;           // fully outside this plane
            if (da < 0) {                           // entering
                t0 = max(t0, da / (da - db));
            } else if (db < 0) {                    // leaving
                t1 = min(t1, da / (da - db));
            }
            if (t0 > t1) return;
        }
        float[] p = new float[4];
        float[] q = new float[4];
        for (int c = 0; c < 4; c++) {
            p[c] = a[c] + t0 * (b[c] - a[c]);
            q[c] = a[c] + t1 * (b[c] - a[c]);
        }
        float x1 = map(p[0] / p[3], -1, 1, renderer_size.x, renderer_size.z);
        float y1 = map(p[1] / p[3], -1, 1, renderer_size.y, renderer_size.w);
        float x2 = map(q[0] / q[3], -1, 1, renderer_size.x, renderer_size.z);
        float y2 = map(q[1] / q[3], -1, 1, renderer_size.y, renderer_size.w);
        CGLine(x1, y1, x2, y2);
    }

    String getGameObjectName() {
        return name;
    }

    Matrix4 localToWorld() {
        // TODO HW3
        // You need to calculate the model Matrix here.
        // M = T * Ry * Rx * Rz * S  (inverse of worldToLocal)
        return Matrix4.Trans(transform.position)
                .mult(Matrix4.RotY(transform.rotation.y))
                .mult(Matrix4.RotX(transform.rotation.x))
                .mult(Matrix4.RotZ(transform.rotation.z))
                .mult(Matrix4.Scale(transform.scale));

    }

    Matrix4 worldToLocal() {
        return Matrix4.Scale(transform.scale.inv()).mult(Matrix4.RotZ(-transform.rotation.z))
                .mult(Matrix4.RotX(-transform.rotation.x)).mult(Matrix4.RotY(-transform.rotation.y))
                .mult(Matrix4.Trans(transform.position.mult(-1)));
    }

    Vector3 forward() {
        return (Matrix4.RotZ(transform.rotation.z).mult(Matrix4.RotX(transform.rotation.y))
                .mult(Matrix4.RotY(transform.rotation.x)).zAxis()).mult(-1);
    }
}
