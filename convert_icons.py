import os
import re
import xml.etree.ElementTree as ET

src_dir = r"c:\Users\ACER\AndroidStudioProjects\ai-food-calo\app\src\main\res\drawable"
dst_dir = r"c:\Users\ACER\AndroidStudioProjects\ai_food_calo_flutter\assets\icons"
os.makedirs(dst_dir, exist_ok=True)

color_map = {
    "@color/text_primary": "currentColor",
    "@color/text_secondary": "#6E7772",
    "@color/accent_green": "#3F8A63",
    "@color/accent_orange": "#FF6B4A",
    "@color/accent_red": "#EF5B67",
    "@color/accent_blue": "#4E91D9",
    "@color/text_carbs": "#E8A23A",
    "@color/outline_warm": "#DADFD7",
    "@color/forest": "#000000",
    "@color/white": "#FFFFFF",
    "@color/black": "#000000",
    "@android:color/transparent": "none",
    "@android:color/white": "#FFFFFF",
    "@android:color/black": "#000000",
}

def clean_color(val):
    if not val or val in ("@android:color/transparent", "#00000000", "transparent"):
        return "none"
    if val in color_map:
        return color_map[val]
    if val.startswith("@color/"):
        return "currentColor"
    if val.startswith("#"):
        if len(val) == 9:  # #AARRGGBB
            return "#" + val[3:]
        return val
    return "currentColor"

def convert_node(elem):
    tag = elem.tag.split("}")[-1]
    attrs = {}
    for k, v in elem.attrib.items():
        k = k.split("}")[-1]
        attrs[k] = v

    if tag == "vector":
        w = attrs.get("width", "24dp").replace("dp", "")
        h = attrs.get("height", "24dp").replace("dp", "")
        vw = attrs.get("viewportWidth", w)
        vh = attrs.get("viewportHeight", h)
        svg_children = "".join(convert_node(child) for child in elem)
        return f'<svg xmlns="http://www.w3.org/2000/svg" width="{w}" height="{h}" viewBox="0 0 {vw} {vh}">\n{svg_children}\n</svg>'

    elif tag == "path":
        d = attrs.get("pathData", "")
        fill = clean_color(attrs.get("fillColor"))
        stroke = clean_color(attrs.get("strokeColor"))
        sw = attrs.get("strokeWidth")
        cap = attrs.get("strokeLineCap")
        join = attrs.get("strokeLineJoin")
        fill_type = attrs.get("fillType")

        parts = [f'd="{d}"']
        if fill != "none":
            parts.append(f'fill="{fill}"')
        else:
            parts.append('fill="none"')

        if stroke != "none":
            parts.append(f'stroke="{stroke}"')
            if sw:
                parts.append(f'stroke-width="{sw}"')
            if cap:
                parts.append(f'stroke-linecap="{cap}"')
            if join:
                parts.append(f'stroke-linejoin="{join}"')
        if fill_type == "evenOdd":
            parts.append('fill-rule="evenodd"')

        return f'  <path {" ".join(parts)}/>\n'

    elif tag == "group":
        children = "".join(convert_node(child) for child in elem)
        transforms = []
        tx = attrs.get("translateX", "0")
        ty = attrs.get("translateY", "0")
        if tx != "0" or ty != "0":
            transforms.append(f"translate({tx}, {ty})")
        rot = attrs.get("rotation")
        if rot:
            px = attrs.get("pivotX", "0")
            py = attrs.get("pivotY", "0")
            transforms.append(f"rotate({rot} {px} {py})")
        tf_attr = f' transform="{" ".join(transforms)}"' if transforms else ""
        return f"  <g{tf_attr}>\n{children}  </g>\n"

    return ""

count = 0
for fname in os.listdir(src_dir):
    if fname.endswith(".xml"):
        fpath = os.path.join(src_dir, fname)
        try:
            tree = ET.parse(fpath)
            root = tree.getroot()
            if root.tag.endswith("vector"):
                svg_content = convert_node(root)
                out_name = os.path.splitext(fname)[0] + ".svg"
                with open(os.path.join(dst_dir, out_name), "w", encoding="utf-8") as out_f:
                    out_f.write(svg_content)
                count += 1
        except Exception as e:
            pass

print(f"SUCCESS: Converted {count} vector drawables to SVG in {dst_dir}")
