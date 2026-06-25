import cv2
import numpy as np
import sys

def edge_points(img, num_points):
    gray = cv2.cvtColor(img, cv2.COLOR_BGR2GRAY)
    edges = cv2.Canny(gray, 50, 150)
    coords = np.column_stack(np.where(edges > 0))
    if len(coords) == 0:
        return np.empty((0, 2), dtype=np.float32)
    if len(coords) > num_points:
        indices = np.random.choice(len(coords), num_points, replace=False)
        coords = coords[indices]
    return coords[:, ::-1].astype(np.float32)

def adaptive_points(img, base_points=2000):
    h, w = img.shape[:2]
    area = h * w
    total = int(base_points * (area / (1920*1080)))
    total = max(1000, min(total, 15000))

    grid_pts = []
    step = max(2, int(np.sqrt(h * w / (total * 0.5))))
    for y in range(0, h, step):
        for x in range(0, w, step):
            jx = x + np.random.randint(-step//4, step//4+1)
            jy = y + np.random.randint(-step//4, step//4+1)
            jx = np.clip(jx, 0, w-1)
            jy = np.clip(jy, 0, h-1)
            grid_pts.append([jx, jy])

    ep = edge_points(img, int(total * 0.5))
    if len(ep) > 0:
        grid_pts.extend(ep.tolist())

    corners = [[0,0],[w-1,0],[0,h-1],[w-1,h-1]]
    mids = [[w//2,0],[w//2,h-1],[0,h//2],[w-1,h//2]]
    grid_pts.extend(corners)
    grid_pts.extend(mids)

    pts = np.array(grid_pts, dtype=np.float32)
    pts = np.unique(pts, axis=0)
    return pts

def triangle_color(img, pts):
    h, w = img.shape[:2]
    mask = np.zeros((h, w), dtype=np.uint8)
    poly = pts.astype(np.int32).reshape((-1, 1, 2))
    cv2.fillConvexPoly(mask, poly, 255)
    region = cv2.bitwise_and(img, img, mask=mask)
    pixels = region[mask > 0]
    if len(pixels) == 0:
        return img[int(np.mean(pts[:,1])), int(np.mean(pts[:,0]))].tolist()
    return np.median(pixels, axis=0).astype(np.uint8).tolist()

def lowpoly(input_path, output_path, quality=2):
    img = cv2.imread(input_path)
    if img is None:
        print(f"Error: {input_path}")
        return False
    h, w = img.shape[:2]

    img_blur = cv2.GaussianBlur(img, (3,3), 0)
    points = adaptive_points(img_blur, 2000 * quality)

    rect = (0, 0, w+1, h+1)
    subdiv = cv2.Subdiv2D(rect)
    for p in points:
        px, py = float(np.clip(p[0], 0, w-1)), float(np.clip(p[1], 0, h-1))
        try:
            subdiv.insert((px, py))
        except:
            pass

    tris = subdiv.getTriangleList()
    result = img.copy()

    for t in tris:
        v = [(t[0], t[1]), (t[2], t[3]), (t[4], t[5])]
        idx = []
        for vx, vy in v:
            if vx < 0 or vy < 0 or vx >= w or vy >= h:
                idx = []
                break
            dists = np.sum((points - [vx, vy])**2, axis=1)
            i = np.argmin(dists)
            if np.sqrt(dists[i]) < 3:
                idx.append(i)
            else:
                idx = []
                break
        if len(idx) == 3:
            tri_pts = points[idx]
            color = triangle_color(img, tri_pts)
            cv2.fillConvexPoly(result, tri_pts.astype(np.int32), color)

    cv2.imwrite(output_path, result, [cv2.IMWRITE_PNG_COMPRESSION, 3])
    print(f"OK: {output_path}")
    return True

if __name__ == "__main__":
    if len(sys.argv) < 3:
        print("Uso: python lowpoly.py input.png output.png [quality:1-3]")
        sys.exit(1)
    q = int(sys.argv[3]) if len(sys.argv) > 3 else 2
    lowpoly(sys.argv[1], sys.argv[2], q)
