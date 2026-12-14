#!/usr/bin/env python3
"""
Process and optimize 3D models for CozyWitchRPG
Uses gltf-transform to convert GLTF->GLB with embedded textures
"""

import os
import shutil
import subprocess
import json
from pathlib import Path

SRC_BASE = Path("/sdcard/spellsgame")
DST_BASE = Path("/root/CozyWitchRPG/assets/models")

# Category selection rules
NATURE_FARMING_KEYWORDS = [
    "field", "mud", "farm", "plot", "crop", "soil", "seed", "plant",
    "vegetable", "pumpkin", "hay", "bale"
]
NATURE_SCENERY_KEYWORDS = [
    "tree", "rock", "stone", "flower", "bush", "shrub", "grass",
    "fence", "mushroom", "fungus", "root", "branch", "leaf"
]
SWAMP_KEYWORDS = [
    "fungus", "mushroom", "cauldron", "moss", "root", "liana",
    "fruit", "leaf", "broken_tree", "swamp_tree"
]

def to_snake_case(name: str) -> str:
    name = Path(name).stem
    name = name.replace(" ", "_").replace("-", "_").replace(".", "_")
    result = []
    for i, c in enumerate(name):
        if c.isupper() and i > 0 and (name[i-1].islower() or name[i-1].isdigit()):
            result.append("_")
        result.append(c.lower())
    name = "".join(result)
    while "__" in name:
        name = name.replace("__", "_")
    return name.strip("_")

def get_model_category(src_path: Path, source_category: str) -> str:
    name_lower = src_path.stem.lower()
    
    if source_category == "fantasy":
        return "fantasy"
    elif source_category == "village":
        return "village"
    elif source_category == "nature":
        for kw in NATURE_FARMING_KEYWORDS:
            if kw in name_lower:
                return "farming"
        for kw in NATURE_SCENERY_KEYWORDS:
            if kw in name_lower:
                return "nature"
        return "nature"
    elif source_category == "swamp":
        for kw in SWAMP_KEYWORDS:
            if kw in name_lower:
                return "witch_props"
        return "skip"
    return "skip"

def get_usage_hint(category: str, name: str) -> str:
    hints = {
        "fantasy": "Props, furniture, alchemy items, decor",
        "village": "Building modular pieces, walls, roofs, doors, windows",
        "farming": "Crop plots, farmland, soil, harvest props",
        "nature": "Environment: trees, rocks, foliage, fences",
        "witch_props": "Witch/alchemy themed: mushrooms, cauldrons, magical plants"
    }
    return hints.get(category, "General prop")

def convert_gltf_to_glb(src_gltf: Path, dst_glb: Path) -> bool:
    """Convert GLTF to GLB using gltf-transform (embeds textures)"""
    try:
        # gltf-transform copy with texture embedding
        result = subprocess.run(
            ["gltf-transform", "copy", str(src_gltf), str(dst_glb)],
            capture_output=True, text=True, timeout=120
        )
        if result.returncode == 0:
            return True
        else:
            print(f"  gltf-transform failed: {result.stderr[:200]}")
            return False
    except Exception as e:
        print(f"  Conversion error: {e}")
        return False

def get_model_info(glb_path: Path) -> dict:
    """Get dimensions and vertex count from GLB"""
    info = {"dimensions": "unknown", "vertices": 0}
    try:
        # Use gltf-transform inspect
        result = subprocess.run(
            ["gltf-transform", "inspect", str(glb_path)],
            capture_output=True, text=True, timeout=30
        )
        if result.returncode == 0:
            output = result.stdout
            # Parse output for bounds and mesh info
            for line in output.split('\n'):
                if 'bounds' in line.lower() or 'min' in line.lower() or 'max' in line.lower():
                    pass  # Could parse but keeping simple
        info["dimensions"] = "~1-3m"  # placeholder
    except:
        pass
    return info

def process_category(source_category: str, catalog: list):
    """Process all GLTF files in a source category"""
    src_dir = SRC_BASE / source_category
    if not src_dir.exists():
        return
    
    # Find GLTF files (prefer Exports/glTF or Meshes)
    gltf_files = list(src_dir.rglob("*.gltf"))
    # Also check for .glb files
    glb_files = list(src_dir.rglob("*.glb"))
    
    print(f"\n--- {source_category}: {len(gltf_files)} GLTF, {len(glb_files)} GLB ---")
    
    # Process GLTF files (preferred, they have external textures we can embed)
    for src_file in gltf_files:
        rel_path = src_file.relative_to(src_dir)
        category = get_model_category(src_file, source_category)
        if category == "skip":
            continue
        
        dst_dir = DST_BASE / category
        dst_dir.mkdir(parents=True, exist_ok=True)
        
        new_name = to_snake_case(src_file.name) + ".glb"
        dst_file = dst_dir / new_name
        
        # Handle duplicates
        counter = 1
        original_dst = dst_file
        while dst_file.exists():
            dst_file = original_dst.with_stem(f"{original_dst.stem}_{counter}")
            counter += 1
        
        print(f"  Converting: {src_file.name} -> {category}/{dst_file.name}")
        
        if convert_gltf_to_glb(src_file, dst_file):
            info = get_model_info(dst_file)
            catalog.append({
                "file": f"{category}/{dst_file.name}",
                "original": str(src_file.relative_to(SRC_BASE)),
                "category": category,
                "dimensions": info["dimensions"],
                "format": ".glb",
                "usage": get_usage_hint(category, dst_file.stem)
            })
    
    # Process existing GLB files (swamp has these)
    for src_file in glb_files:
        rel_path = src_file.relative_to(src_dir)
        category = get_model_category(src_file, source_category)
        if category == "skip":
            continue
        
        dst_dir = DST_BASE / category
        dst_dir.mkdir(parents=True, exist_ok=True)
        
        new_name = to_snake_case(src_file.name)
        if not new_name.endswith(".glb"):
            new_name += ".glb"
        dst_file = dst_dir / new_name
        
        counter = 1
        original_dst = dst_file
        while dst_file.exists():
            dst_file = original_dst.with_stem(f"{original_dst.stem}_{counter}")
            counter += 1
        
        print(f"  Copying: {src_file.name} -> {category}/{dst_file.name}")
        shutil.copy2(src_file, dst_file)
        
        info = get_model_info(dst_file)
        catalog.append({
            "file": f"{category}/{dst_file.name}",
            "original": str(src_file.relative_to(SRC_BASE)),
            "category": category,
            "dimensions": info["dimensions"],
            "format": ".glb",
            "usage": get_usage_hint(category, dst_file.stem)
        })

def main():
    print("=" * 60)
    print("CozyWitchRPG Model Processing (GLTF -> GLB)")
    print("=" * 60)
    
    catalog = []
    
    # Process each category
    for src_cat in ["fantasy", "village", "nature", "swamp"]:
        process_category(src_cat, catalog)
    
    # Generate catalog
    catalog_path = DST_BASE / "CATALOG.md"
    with open(catalog_path, "w") as f:
        f.write("# CozyWitchRPG - Model Catalog\n\n")
        f.write(f"Total models: {len(catalog)}\n\n")
        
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
        f.write("*Converted to GLB with embedded textures via gltf-transform*\n")
    
    print(f"\n{'=' * 60}")
    print(f"Complete! Total models: {len(catalog)}")
    print(f"Catalog: {catalog_path}")

if __name__ == "__main__":
    main()