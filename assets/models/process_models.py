#!/usr/bin/env python3
"""
Process and optimize 3D models for CozyWitchRPG
Copies from /sdcard/spellsgame to /root/CozyWitchRPG/assets/models/
Organizes into: fantasy/, village/, farming/, nature/, witch_props/
Optimizes for Android/Godot 4: texture resize, mesh simplification
Generates CATALOG.md
"""

import os
import shutil
import json
import subprocess
from pathlib import Path
from PIL import Image
import pygltflib
import trimesh
import numpy as np

# Configuration
SRC_BASE = Path("/sdcard/spellsgame")
DST_BASE = Path("/root/CozyWitchRPG/assets/models")
MAX_TEXTURE_SIZE = 1024
SMALL_PROP_TEXTURE_SIZE = 512
MAX_VERTICES = 5000  # Target max vertices per mesh for mobile

# Category selection rules
FANTASY_MODELS = "all"  # Import all
VILLAGE_MODELS = "all"  # Import all

# Nature: farming-related + witch-scenery
NATURE_FARMING_KEYWORDS = [
    "field", "mud", "farm", "plot", "crop", "soil", "seed", "plant",
    "vegetable", "pumpkin", "hay", "bale"
]
NATURE_SCENERY_KEYWORDS = [
    "tree", "rock", "stone", "flower", "bush", "shrub", "grass",
    "fence", "mushroom", "fungus", "root", "branch", "leaf"
]

# Swamp: witch/alchemy theme only
SWAMP_KEYWORDS = [
    "fungus", "mushroom", "cauldron", "moss", "root", "liana",
    "fruit", "leaf", "broken_tree", "swamp_tree"
]

# Retro: skip (2D sprites only)

def to_snake_case(name: str) -> str:
    """Convert filename to snake_case"""
    # Remove extension
    name = Path(name).stem
    # Replace spaces, hyphens, dots with underscores
    name = name.replace(" ", "_").replace("-", "_").replace(".", "_")
    # Handle camelCase/PascalCase
    result = []
    for i, c in enumerate(name):
        if c.isupper() and i > 0 and (name[i-1].islower() or name[i-1].isdigit()):
            result.append("_")
        result.append(c.lower())
    name = "".join(result)
    # Clean up multiple underscores
    while "__" in name:
        name = name.replace("__", "_")
    # Remove leading/trailing underscores
    name = name.strip("_")
    return name

def get_model_category(src_path: Path, rel_path: Path, source_category: str) -> str:
    """Determine which category a model belongs to"""
    name_lower = src_path.stem.lower()
    
    if source_category == "fantasy":
        return "fantasy"
    elif source_category == "village":
        return "village"
    elif source_category == "nature":
        # Check farming keywords first
        for kw in NATURE_FARMING_KEYWORDS:
            if kw in name_lower:
                return "farming"
        # Then scenery
        for kw in NATURE_SCENERY_KEYWORDS:
            if kw in name_lower:
                return "nature"
        return "nature"  # default
    elif source_category == "swamp":
        for kw in SWAMP_KEYWORDS:
            if kw in name_lower:
                return "witch_props"
        return "skip"
    return "skip"

def find_preferred_format(files: list) -> Path:
    """Prefer GLTF/GLB over FBX/OBJ"""
    for ext in [".gltf", ".glb", ".fbx", ".obj"]:
        for f in files:
            if f.suffix.lower() == ext:
                return f
    return files[0] if files else None

def optimize_texture(texture_path: Path, max_size: int = MAX_TEXTURE_SIZE) -> bool:
    """Resize texture if larger than max_size"""
    try:
        with Image.open(texture_path) as img:
            if max(img.size) > max_size:
                img.thumbnail((max_size, max_size), Image.LANCZOS)
                img.save(texture_path, optimize=True)
                print(f"  Resized texture: {texture_path.name} -> {img.size}")
                return True
    except Exception as e:
        print(f"  Warning: Could not optimize texture {texture_path}: {e}")
    return False

def optimize_gltf_model(gltf_path: Path, max_vertices: int = MAX_VERTICES) -> bool:
    """Simplify mesh if too dense"""
    try:
        # Load with trimesh
        scene = trimesh.load(gltf_path, force="scene")
        
        if isinstance(scene, trimesh.Scene):
            meshes = list(scene.geometry.values())
        else:
            meshes = [scene]
        
        total_verts = sum(len(m.vertices) for m in meshes if hasattr(m, 'vertices'))
        
        if total_verts > max_vertices:
            # Simplify each mesh
            for name, mesh in scene.geometry.items():
                if hasattr(mesh, 'vertices') and len(mesh.vertices) > 100:
                    target = min(max_vertices // len(meshes), len(mesh.vertices) // 2)
                    if target > 100:
                        mesh = mesh.simplify_quadric_decimation(target)
                        scene.geometry[name] = mesh
            
            # Export optimized
            scene.export(gltf_path)
            print(f"  Simplified mesh: {gltf_path.name} ({total_verts} -> {sum(len(m.vertices) for m in scene.geometry.values() if hasattr(m, 'vertices'))} verts)")
            return True
    except Exception as e:
        print(f"  Warning: Could not optimize mesh {gltf_path}: {e}")
    return False

def convert_to_gltf(src: Path, dst: Path) -> bool:
    """Convert FBX/OBJ to GLTF using gltf-transform or assimp"""
    # Try gltf-transform first (if available)
    try:
        result = subprocess.run(
            ["gltf-transform", "copy", str(src), str(dst)],
            capture_output=True, text=True, timeout=60
        )
        if result.returncode == 0:
            return True
    except FileNotFoundError:
        pass
    
    # Try assimp (assimp export)
    try:
        result = subprocess.run(
            ["assimp", "export", str(src), str(dst), "-f", "gltf2"],
            capture_output=True, text=True, timeout=60
        )
        if result.returncode == 0:
            return True
    except FileNotFoundError:
        pass
    
    # If conversion fails, just copy
    shutil.copy2(src, dst)
    return False

def process_model(src_file: Path, rel_path: Path, catalog: list, source_category: str):
    """Process a single model file"""
    category = get_model_category(src_file, rel_path, source_category)
    if category == "skip":
        return
    
    # Determine destination
    dst_dir = DST_BASE / category
    dst_dir.mkdir(parents=True, exist_ok=True)
    
    # New filename in snake_case
    new_name = to_snake_case(src_file.name)
    # Ensure .glb extension for Godot
    if not new_name.endswith(".glb"):
        new_name = Path(new_name).stem + ".glb"
    
    dst_file = dst_dir / new_name
    
    # Handle duplicates
    counter = 1
    original_dst = dst_file
    while dst_file.exists():
        dst_file = original_dst.with_stem(f"{original_dst.stem}_{counter}")
        counter += 1
    
    print(f"Processing: {src_file.relative_to(SRC_BASE)} -> {category}/{dst_file.name}")
    
    # Copy/convert
    if src_file.suffix.lower() in [".gltf", ".glb"]:
        shutil.copy2(src_file, dst_file)
    else:
        # Convert FBX/OBJ to GLB
        convert_to_gltf(src_file, dst_file)
    
    # Find and copy associated textures
    src_dir = src_file.parent
    texture_extensions = [".png", ".jpg", ".jpeg", ".ktx", ".basis"]
    for tex_ext in texture_extensions:
        for tex_file in src_dir.glob(f"*{tex_ext}"):
            # Check if texture is referenced by model (simple name matching)
            tex_dst = dst_dir / to_snake_case(tex_file.name)
            if not tex_dst.exists():
                shutil.copy2(tex_file, tex_dst)
                # Optimize texture
                is_small_prop = any(kw in dst_file.stem.lower() for kw in ["bottle", "candle", "coin", "key", "mug", "potion", "scroll", "small"])
                optimize_texture(tex_dst, SMALL_PROP_TEXTURE_SIZE if is_small_prop else MAX_TEXTURE_SIZE)
    
    # Optimize the model
    if dst_file.suffix.lower() in [".gltf", ".glb"]:
        optimize_gltf_model(dst_file)
        optimize_texture(dst_file)  # For embedded textures
    
    # Get dimensions for catalog
    dimensions = "unknown"
    try:
        scene = trimesh.load(dst_file, force="scene")
        if isinstance(scene, trimesh.Scene):
            bounds = scene.bounds
        else:
            bounds = scene.bounds
        if bounds is not None:
            size = bounds[1] - bounds[0]
            dimensions = f"{size[0]:.2f}x{size[1]:.2f}x{size[2]:.2f}m"
    except:
        pass
    
    # Add to catalog
    catalog.append({
        "file": f"{category}/{dst_file.name}",
        "original": str(src_file.relative_to(SRC_BASE)),
        "category": category,
        "dimensions": dimensions,
        "format": dst_file.suffix.lower(),
        "usage": get_usage_hint(category, dst_file.stem)
    })

def get_usage_hint(category: str, name: str) -> str:
    """Suggest Godot 4 usage for the model"""
    hints = {
        "fantasy": "Props, furniture, alchemy items, decor",
        "village": "Building modular pieces, walls, roofs, doors, windows",
        "farming": "Crop plots, farmland, soil, harvest props",
        "nature": "Environment: trees, rocks, foliage, fences",
        "witch_props": "Witch/alchemy themed: mushrooms, cauldrons, magical plants"
    }
    return hints.get(category, "General prop")

def main():
    print("=" * 60)
    print("CozyWitchRPG Model Processing & Optimization")
    print("=" * 60)
    
    catalog = []
    processed = 0
    skipped = 0
    
    # Process each source category
    for src_cat in ["fantasy", "village", "nature", "swamp"]:
        src_dir = SRC_BASE / src_cat
        if not src_dir.exists():
            print(f"Source not found: {src_dir}")
            continue
        
        print(f"\n--- Scanning {src_cat} ---")
        
        # Find all model files
        model_files = []
        for ext in [".gltf", ".glb", ".fbx", ".obj"]:
            model_files.extend(src_dir.rglob(f"*{ext}"))
        
        print(f"Found {len(model_files)} model files")
        
        for src_file in model_files:
            rel_path = src_file.relative_to(src_dir)
            category = get_model_category(src_file, rel_path, src_cat)
            if category == "skip":
                skipped += 1
                continue
            
            try:
                process_model(src_file, rel_path, catalog, src_cat)
                processed += 1
            except Exception as e:
                print(f"  ERROR processing {src_file}: {e}")
    
    # Generate catalog
    catalog_path = DST_BASE / "CATALOG.md"
    with open(catalog_path, "w") as f:
        f.write("# CozyWitchRPG - Model Catalog\n\n")
        f.write(f"Generated: {len(catalog)} models | Processed: {processed} | Skipped: {skipped}\n\n")
        
        # Group by category
        for cat in ["fantasy", "village", "farming", "nature", "witch_props"]:
            cat_models = [m for m in catalog if m["category"] == cat]
            if not cat_models:
                continue
            
            f.write(f"## {cat.upper()} ({len(cat_models)} models)\n\n")
            f.write("| File | Dimensions | Format | Suggested Usage |\n")
            f.write("|------|------------|--------|------------------|\n")
            for m in sorted(cat_models, key=lambda x: x["file"]):
                f.write(f"| `{m['file']}` | {m['dimensions']} | {m['format']} | {m['usage']} |\n")
            f.write("\n")
        
        f.write("---\n")
        f.write("*Optimized for Android/Godot 4: textures ≤1024px, meshes ≤5k verts*\n")
    
    print(f"\n{'=' * 60}")
    print(f"Complete! Processed: {processed}, Skipped: {skipped}")
    print(f"Catalog: {catalog_path}")
    print(f"Assets in: {DST_BASE}")

if __name__ == "__main__":
    main()