#!/usr/bin/env python3
"""
A.2 — 等价 sample_search_face：Launch → FeatureHub → 检测 → 提特征 → 入库 → 检索。
依赖：pip install inspireface opencv-python-headless（或 opencv-python）
用法：python3 a2_featurehub_image_smoke.py <pack_file> <image_file> [db_path]
"""
from __future__ import annotations

import argparse
import os
import sys


def _imread(path: str):
    import cv2
    import numpy as np

    with open(path, "rb") as f:
        buf = np.frombuffer(f.read(), dtype=np.uint8)
    img = cv2.imdecode(buf, cv2.IMREAD_COLOR)
    return img


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("pack", help="InspireFace 资源包文件路径（如 Gundam_RK3588）")
    ap.add_argument("image", help="测试图片路径")
    ap.add_argument(
        "db",
        nargs="?",
        default="/tmp/inspireface_a2_smoke.db",
        help="FeatureHub SQLite 路径（默认 /tmp/inspireface_a2_smoke.db）",
    )
    args = ap.parse_args()

    if not os.path.isfile(args.pack):
        print("ERROR: pack not found:", args.pack, file=sys.stderr)
        return 2
    if not os.path.isfile(args.image):
        print("ERROR: image not found:", args.image, file=sys.stderr)
        return 2

    try:
        import inspireface as isf
        from inspireface.param import HF_ENABLE_FACE_RECOGNITION, HF_DETECT_MODE_ALWAYS_DETECT
    except ImportError as e:
        print("ERROR: pip install inspireface opencv-python", e, file=sys.stderr)
        return 2

    # 可重复运行：清库文件并重载
    try:
        if os.path.isfile(args.db):
            os.remove(args.db)
    except OSError:
        pass

    if isf.query_launch_status():
        try:
            isf.feature_hub_disable()
        except Exception:
            pass
        isf.terminate()

    if not isf.launch(model_name="local_pack", resource_path=os.path.abspath(args.pack)):
        print("ERROR: HFLaunchInspireFace failed", file=sys.stderr)
        return 1

    # 缩略图等非常规宽度易触发 RGA stride 对齐失败，强制 CPU 图像后端以提高稳定性
    try:
        isf.switch_image_processing_backend(isf.HF_IMAGE_PROCESSING_CPU)
    except Exception as exc:
        print("WARN: could not switch to CPU image backend:", exc)

    cfg = isf.FeatureHubConfiguration(
        primary_key_mode=isf.HF_PK_MANUAL_INPUT,
        enable_persistence=True,
        persistence_db_path=os.path.abspath(args.db),
        search_threshold=0.32,
        search_mode=isf.HF_SEARCH_MODE_EXHAUSTIVE,
    )
    isf.feature_hub_enable(cfg)

    session = None
    try:
        session = isf.InspireFaceSession(
            HF_ENABLE_FACE_RECOGNITION,
            detect_mode=HF_DETECT_MODE_ALWAYS_DETECT,
            max_detect_num=5,
            detect_pixel_level=320,
            track_by_detect_mode_fps=-1,
        )

        img = _imread(args.image)
        if img is None:
            print("ERROR: imdecode failed", args.image, file=sys.stderr)
            return 1

        faces = session.face_detection(img)
        if not faces:
            print("ERROR: no face in image", file=sys.stderr)
            return 1

        feat = session.face_feature_extract(img, faces[0])
        custom_id = 90001
        isf.feature_hub_face_insert(isf.FaceIdentity(feat, id=custom_id))

        result = isf.feature_hub_face_search(feat)
        if result.similar_identity.id != custom_id:
            print(
                "ERROR: search id mismatch",
                result.similar_identity.id,
                "expected",
                custom_id,
                "conf",
                result.confidence,
                file=sys.stderr,
            )
            return 1

        print(
            "A.2 OK: faces=%d feature_dim=%d search_conf=%.4f id=%d"
            % (len(faces), feat.size, result.confidence, result.similar_identity.id)
        )
        return 0
    finally:
        if session is not None:
            try:
                session.release()
            except Exception:
                pass
        try:
            isf.feature_hub_disable()
        except Exception:
            pass
        try:
            isf.terminate()
        except Exception:
            pass


if __name__ == "__main__":
    sys.exit(main())
